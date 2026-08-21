# NOAH SongBook — data model

Derived from `Entity Diagram.drawio`. This document records **where the implemented schema
departs from that diagram, and why**, so the diagram can be brought back into line.

Implemented in [`../supabase/01_schema.sql`](../supabase/01_schema.sql).

Conventions throughout: `snake_case` names, `uuid` primary keys with `gen_random_uuid()`,
`created_at` / `updated_at` (trigger-maintained) and `deleted_at` soft delete on every
tenant-owned table.

---

## 1. Tenancy

**The church is the tenant.** Every tenant-owned table carries `church_id`, and RLS keys off it.

The diagram had `Apostleship.ChurchID` but no `Church` table, so the tenant root did not exist.
Added `church`. `Apostleship` remains the level below it.

Two deliberate exceptions carry no `church_id`:

| Table | Why |
|---|---|
| `language`, `songbook_type`, `voice_part`, `choir_type` | Global lookups. Guests must read them before login to render the language dropdown and voice selector. |
| `song` (nullable `church_id`) | `NULL` marks a **canonical** song — the shared standard repertoire, usable by every church. Only `system_user` may create these. A church-specific song sets `church_id`. |

---

## 2. Changes to the song side of the diagram

### 2.1 `SongBookCollection` → `songbook_song` — the cardinality bug

The diagram had:

```
SongBook.SongBookCollectionID (FK) ──> SongBookCollection.SongBookCollectionID (PK)
                                       SongBookCollection.SongID (FK)
```

Because `SongBookCollectionID` was the **primary key**, each collection row could hold exactly
one `SongID`, and each songbook pointed at exactly one collection row. **Every songbook could
therefore contain exactly one song.**

Replaced with a conventional many-to-many:

```sql
songbook_song (
  songbook_id, song_id,        -- composite PK
  number_in_book, position
)
```

`songbook.songbook_collection_id` is gone; the relationship is now expressed only by this join.

### 2.2 Song numbering moved onto the join

The diagram put `SongNumber` and `SongUserAssignedNo` on `Song`. But the same hymn is **#1 in the
standard hymnal and #7 in a choir book** — a per-song number cannot express that.

- `songbook_song.number_in_book` — the number as printed in *that* book. This is what the
  "type a number to jump to a song" feature searches, and it is uniquely indexed per songbook.
- `song.canonical_number` — the song's number in the canonical repertoire (retained).
- `song.user_assigned_number` — free-text local reference (retained).

### 2.3 `Voice` → `song_voice` — the missing voice identity

`Voice Object` held `SongID`, `VoiceID (PK)` and `MP3URL`, but **no column saying which voice it
was**. The requirement "listen to an MP3 of a specific voice" was not satisfiable.

```sql
voice_part  (id, code, name, sort_order)   -- soprano | alto | tenor | bass | full | accompaniment
song_voice  (id, song_id, voice_part_id, mp3_url, duration_ms, is_default)
            UNIQUE (song_id, voice_part_id)
```

`is_default` marks the track that plays when a community with no organist connects a phone to the
PA system — normally `full` (full accompaniment).

### 2.4 `SongScoring` split in two

One column could not serve both purposes the requirements ask for:

- `song.score_pdf_url` — the **scanned PDF** of the song including its scoring.
- `song.score_notation` — optional machine-readable notation, for future rendering.

### 2.5 Timing metadata added

`key_signature`, `tempo_bpm`, `time_signature` on `song`.

This is what makes *"communities practise independently but with the same song and the same
timing"* actually enforceable: every community sees the same key and tempo alongside the same
reference recording. It is also the foundation for live leader-follower sync later, so adding it
now avoids a migration then.

### 2.6 Lyrics — grain kept, structure added

The diagram's one-row-per-line design is retained (it leaves room for per-line highlighting during
synced practice). Two columns were missing, without which verses cannot be rendered:

```sql
lyric_line (
  id, song_id, language_id,
  stanza_number, line_number, line_text, is_refrain
)
UNIQUE (song_id, language_id, stanza_number, line_number)
```

- `LyricsLanguageID` now has a real `language` table behind it.
- The column is `line_text`, not `text`, to avoid colliding with the type name.
- **Convention:** `stanza_number = 0` together with `is_refrain = true` marks the refrain. The UI
  renders it after each stanza rather than at the position implied by its sort order.

---

## 3. New tables the diagram implied but never defined

### 3.1 `event` and `event_songbook`

`Choir.EventID (FK)` pointed at an entity that did not exist, and events are a core requirement.

```sql
event (
  id, church_id, name,
  event_type event_kind,   -- 'standard' | 'special'
  recurrence_rule,         -- iCalendar RRULE, for regular events
  starts_at, ends_at, location, created_by
)
event_songbook (event_id, songbook_id, position)   -- composite PK
```

`event_songbook` is a join because the requirement is explicit that one event may carry several
songbooks. `recurrence_rule` is what distinguishes a *standard* event recurring at regular
intervals from a *special*, ad-hoc one.

### 3.2 `songbook_share`

Nothing in the diagram could express "share this songbook with other communities".

```sql
songbook_share (
  id, songbook_id,
  scope share_scope,   -- 'community'|'eldership'|'overseership'|'apostleship'|'church'
  target_id,           -- the node being shared with
  shared_by, shared_at, revoked_at
)
```

Sharing is **scoped**, not per-community, so "share with the whole Eldership" is one row rather
than one row per community. `app_community_ancestors()` walks a community up to its church and
emits one `(scope, target_id)` per ancestor; a share matching any of them grants read access.

`revoked_at` makes un-sharing non-destructive and auditable. `target_id` is polymorphic, so a
plain FK is impossible — the `app_validate_songbook_share()` trigger checks the target exists at
the declared scope and refuses cross-church shares.

### 3.3 `profile` and `app_role`

The four required roles existed nowhere, and `auth.users` had no link to the model.

```sql
app_role = 'authenticated_user' | 'super_user' | 'system_user'

profile (
  id -> auth.users(id),
  church_id, community_id, member_id,
  role app_role, display_name, preferred_language_id
)
```

**There is no `guest` role.** An unauthenticated user has no session and therefore no `profile`
row; guest access is expressed purely as the Postgres `anon` role in the policies. That keeps
"can a guest see this?" a single question — `songbook.is_public` — instead of a role check
scattered across every table.

`member_id` is nullable: an account can exist before it is matched to a Member record.

### 3.4 Missing lookups

`SongBookType` and `ChoirType` were referenced as FKs but never defined; so was the language
behind `LyricsLanguageID`. Added `songbook_type`, `choir_type`, `language`.

---

## 4. Organisational hierarchy

Unchanged in shape from the diagram:

```
church > apostleship > overseership > eldership > community > priestship > house_priestship > member
```

Three implementation notes:

1. **Circular foreign keys.** Every `*_responsible_member_id` points at `member`, while `member`
   points back at `house_priestship`. Those columns are created as plain `uuid` and promoted to
   real foreign keys by `ALTER TABLE` at the end of `01_schema.sql`, so the script runs
   top-to-bottom in one pass. They are nullable by necessity — the first member of a new church
   cannot reference a responsible person who does not exist yet.
2. `HousePriestShip` listed `HousePriestShipAddress` **twice** in the diagram; deduplicated.
3. `member` holds PII (identity number, birth date, address). Its read policy is correspondingly
   tighter than the rest of the hierarchy: `system_user` sees all, `super_user` sees their own
   church, and an ordinary user sees **only the one member row they are linked to**.

---

## 5. Access control

Full policy set in [`../supabase/03_policies.sql`](../supabase/03_policies.sql); helpers in
[`../supabase/02_functions.sql`](../supabase/02_functions.sql).

| Role | Read | Write |
|---|---|---|
| `anon` (guest) | Songbooks where `is_public` — the standard hymnal — plus their songs, lyrics and recordings, plus the global lookups | Nothing |
| `authenticated_user` | The above, plus their own community's songbooks, plus books shared with their community or any ancestor node | Own `profile` display fields only |
| `super_user` | Everything within their own church | Songs, songbooks, shares, events in that church |
| `system_user` | Everything, every church | Everything |

### One predicate, in two forms

`app_can_read_songbook` is the single source of truth for read access. `songbook_song`, `song`,
`lyric_line`, `song_voice` and the Storage policies all delegate to it (songs via
`app_can_read_song`, which resolves to "appears in at least one readable songbook").

The `songbook` table's own policy cannot use it, and instead calls
`app_can_read_songbook_row(id, is_public, church_id, owner_community_id)` — the same rules,
reading the row's own columns. The reason is a subtle one, found by exercising the live
project: the id form re-queries `songbook`, and it is `STABLE`, so within a single statement it
sees the pre-statement snapshot. A row being INSERTed is not in that snapshot, so
`insert ... returning` — which is what every PostgREST insert does by default — failed the
SELECT check with *"new row violates row-level security policy"*, for every role including
`system_user`. The row form has no such blind spot, and is cheaper besides.

The same trap applies to `song`, whose policy therefore adds an author clause reading
`church_id` directly. `app_can_read_song` gained the matching branch, because otherwise a song
a `super_user` had just created was invisible to them — and so could never be placed in a
songbook, since the author could not select the song they had authored.

Guests and ordinary members are unaffected by both clauses: for them a song is still only
readable through a songbook they may read.

Consequences worth knowing:

- Guest access to the standard hymnal falls out of `is_public` in one place, rather than being
  special-cased in a dozen policies.
- A song is **not** readable just because it exists. It must be in a songbook you can read. This
  is what stops a guest reaching private choir material by iterating song ids.
- Media inherits song visibility, because `05_storage.sql` matches the Storage object name against
  `song.score_pdf_url` / `song_voice.mp3_url` and then applies the same predicate.

### Why the helpers are `SECURITY DEFINER`

They read `profile`, and they are called *from* the policies that protect `profile` and
`songbook`. An INVOKER function would re-enter those policies and recurse forever. `SECURITY
DEFINER` runs them as the table owner, bypassing RLS **inside the function body only**. Each one
pins `search_path`, which is required to make that safe.

They are prefixed `app_` because `current_role` and `current_user` are reserved in PostgreSQL.

### Two guards that are load-bearing

- **`app_guard_profile_update()`** — RLS cannot restrict *columns*, so the policy that lets a user
  update their own `profile` would otherwise let them set `role = 'system_user'` and take over
  every church. This trigger rejects any change to `role`, `church_id`, `community_id` or
  `member_id` unless the caller is already `system_user`.
- **`app_validate_songbook_share()`** — validates the polymorphic `target_id` and refuses
  cross-church sharing.

### Performance note

Each policy evaluation currently costs a `profile` lookup, and `app_can_read_song` runs an
`EXISTS` over `songbook_song`. That is fine at hymnal scale (thousands of songs). If it becomes
hot, the ordered remedies are:

1. Enable the `custom_access_token_hook` already written in `02_functions.sql`, moving
   `role`/`church_id`/`community_id` into the JWT and eliminating the `profile` lookup.
2. Materialise a `(user_id, songbook_id)` access view, refreshed on share changes.

---

## 6. Offline sync

The client is offline-first: local SQLite (drift) is the read source for every list and lyric
screen, so the UI never blocks on the network.

Two schema decisions exist purely to serve that:

- **`updated_at` on every table**, maintained by the `trg_set_updated_at` trigger. The client
  pulls deltas with `where updated_at > :last_sync`.

  `:last_sync` is stored, and sent back, as **the server's own timestamp string** rather than a
  parsed value. `now()` has microsecond precision while drift stores `DateTime` as whole
  seconds, so a parsed cursor lands a fraction of a second early and `>` re-matches every row
  written in that same second. Running the sync twice against the live project re-pulled all
  338 rows the second time; keeping the string makes the second pass write nothing.
- **`deleted_at` soft delete** instead of `DELETE`. A hard delete is invisible to a delta pull —
  the offline client would keep a song forever. Soft delete makes removals replicate.

Nothing in the app issues a hard `DELETE`; the repositories set `deleted_at` and every read filters
`deleted_at is null`.

**A tombstone must stay readable to replicate.** The original `songbook` read policy required
`deleted_at is null`, which meant a withdrawn book simply vanished from the API — the delta
pull never saw the tombstone, and the book sat on every offline device forever. The policy no
longer filters it; the client does that itself. Access to the book's *contents* is unaffected,
because `app_can_read_songbook` — which the song, lyric, recording and Storage policies use —
still requires `deleted_at is null`, so withdrawing a book does revoke its material.

---

## 7. Entity summary

| Table | Purpose | Deviation from diagram |
|---|---|---|
| `church` | Tenant root | **New** — implied by `Apostleship.ChurchID` |
| `apostleship` … `house_priestship` | Org hierarchy | Duplicate address removed |
| `member` | People | Unchanged; read policy tightened for PII |
| `spiritual_gift_lookup` | Gift/office lookup | Unchanged |
| `language` | Lyric languages | **New** — implied by `LyricsLanguageID` |
| `songbook_type`, `choir_type` | Lookups | **New** — referenced as FKs, never defined |
| `voice_part` | Soprano/Alto/Tenor/Bass/… | **New** — `Voice` had no voice identity |
| `song` | The song | Split `SongScoring`; added key/tempo/time signature |
| `lyric_line` | One line of lyric | Added `stanza_number`, `is_refrain`; `text` → `line_text` |
| `song_voice` | Recording per voice | Replaces `Voice`; adds `voice_part_id` |
| `songbook` | A book of songs | Added `is_public`, `is_default_hymnal`, `owner_community_id` |
| `songbook_song` | Book ↔ song join | **Replaces `SongBookCollection`**; holds `number_in_book` |
| `songbook_share` | Outward sharing | **New** — core requirement, absent from diagram |
| `event`, `event_songbook` | Events + their books | **New** — implied by `Choir.EventID` |
| `choir` | A choir | `SongBookID` retained; `event_id` now a real FK |
| `profile` | Auth ↔ role ↔ church | **New** — the four roles lived nowhere |
