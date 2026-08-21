# NOAH SongBook — Supabase setup

## Status

**Applied successfully on 2026-08-20**, first attempt, no errors. Verified from outside with
only the anon key: a guest sees exactly one songbook (*NOAH Standard Hymnal*), 10 songs, 280
lyric lines and 22 recordings; the private choir books, events, profiles, members and shares
all return zero rows; and `insert` is refused with *permission denied*.

Everything is re-runnable, so you can edit and re-run freely.

Three defects were found and fixed before that run, all of which would have aborted it or left
a hole: the `auth.users` trigger, `gin_trgm_ops` resolution, and EXECUTE on
`custom_access_token_hook` (which needed revoking from `PUBLIC`, not just from `anon` — the
first attempt achieved nothing). Two more surfaced when creating the accounts and are fixed in
[`06_test_users.sql`](06_test_users.sql); three more surfaced when exercising the project as
each role and are fixed in [`07_read_policy_fixes.sql`](07_read_policy_fixes.sql).

Both patch files have been applied to this project, and the role matrix re-verified afterwards:
a guest still sees exactly the one public hymnal, a Bethlehem member still cannot see Sharon's
unshared book, a `super_user` in one church cannot see another church's books, and a member
attempting to set `role = 'system_user'` is still refused while remaining able to change their
own display name.

## How to apply

1. Open your Supabase project → **SQL Editor** → **New query**.
2. Paste the contents of [`all_in_one.sql`](all_in_one.sql) and press **Run**.

If you prefer to go file by file (easier to see which step fails), run them in this order:

| # | File | What it does |
|---|------|--------------|
| 1 | `01_schema.sql` | Enums, lookups, org hierarchy, songs, songbooks, events, indexes |
| 2 | `02_functions.sql` | Access-control helper functions + triggers |
| 3 | `03_policies.sql` | Row Level Security on every table, plus grants |
| 4 | `04_seed.sql` | Lookup values and demo content |
| 5 | `05_storage.sql` | `song-media` bucket and its policies |
| 6 | `06_test_users.sql` | The four test accounts and their roles — **not** in `all_in_one.sql`, run it separately |

`all_in_one.sql` is generated. After editing any numbered file, regenerate it:

```powershell
powershell -ExecutionPolicy Bypass -File supabase/build_all_in_one.ps1
```

## The `auth.users` trigger

`02_functions.sql` creates a trigger on `auth.users` so that a `profile` row appears
automatically on sign-up. Recent Supabase projects sometimes refuse this with **`must be owner
of relation users`** — and because the SQL Editor runs a paste as a single transaction, an
uncaught failure there would roll back all 77 KB. It is therefore wrapped in an exception
handler that downgrades the failure to a notice, so watch the output for which happened.

Either way the app works: `AuthRepository.loadProfile()` creates the missing row after
sign-in, which is why nothing depends on the trigger.

## After applying: create the test users

Run [`06_test_users.sql`](06_test_users.sql). It creates the four accounts, assigns their
church, community and role, and prints what it made. All four share the password
`NoahTest#2026`.

It does **not** go through the Dashboard or the Auth API, for two reasons found the hard way:

- Supabase's Auth API rejects `@example.com` with `email_address_invalid`, so these accounts
  cannot be created by signing up at all.
- `app_guard_profile_update` refused the assignment itself. It only allowed a `system_user` to
  change `role`, and in the SQL Editor `auth.uid()` is null, so `app_is_system()` is false —
  meaning the very first `system_user` had nobody privileged enough to create it. The guard now
  exempts sessions with no JWT, which are the SQL Editor, `psql` and `service_role`; `anon`
  cannot reach the trigger because it has no UPDATE privilege on `profile`.

Because the script sets `email_confirmed_at` itself, it does not matter whether *Confirm
email* is on or off, and no mail is sent. If you switched confirmation off to work around the
above, switch it back on.

An account with no church or community is `authenticated_user` and sees only the public
hymnal. That is the intended default for a fresh registration.

## Verifying it worked

`03_policies.sql` ends with four commented test blocks — guest visibility, member visibility,
super-user tenant isolation, and the privilege-escalation guard. Each runs inside a transaction
that rolls back. Paste them one at a time.

The quickest smoke test:

```sql
begin;
  set local role anon;
  select friendly_name, is_public, is_default_hymnal from public.songbook;
rollback;
```

You should see exactly one row — *NOAH Standard Hymnal*. If you see three, RLS is not being
enforced; check that `03_policies.sql` ran without error.

## What the seed contains

- **1 church** (NOAH) → apostleship → overseership → **Pretoria Eldership** → two communities,
  *Bethlehem* and *Sharon*.
- **10 hymns** with real titles, keys, tempos and time signatures.
- **3 songbooks**:
  - *NOAH Standard Hymnal* — public, the guest landing page, all 10 songs.
  - *Bethlehem Choir Book* — private to Bethlehem, **shared at eldership scope** so Sharon can
    also read it. 3 songs.
  - *Sharon Choir Book* — private, shared with nobody. The negative control: a Bethlehem member
    must not see this.
- **Amazing Grace is #1 in the hymnal and #7 in the choir book.** That is the fixture proving
  `number_in_book` belongs on the join table, and it is what the "search by number" feature
  resolves against.
- **2 events**: a recurring Sunday service and an ad-hoc Apostle service carrying two songbooks.

### Lyrics and media are placeholders

Lyric rows have real *structure* (2 stanzas + refrain, in English/Afrikaans/isiZulu, correctly
ordered) but placeholder *text*: `[EN] Stanza 1, line 1 of "Amazing Grace" - replace via importer`.

This is deliberate. The authoritative words are in your printed hymnals, and a
half-remembered transcription in a book a congregation sings from would be worse than an
obviously fake placeholder. Load the real text with the importer — see
[`../tools/README.md`](../tools/README.md). Note that it must run as the **system
administrator**, because the hymnal's songs are canonical (`church_id is null`) and only a
`system_user` may write those.

Song 10 (*Silent Night*) has **English only**, on purpose — it is the fixture for the
"no lyrics in this language" path in the UI.

Media URLs (`score_pdf_url`, `mp3_url`) point at objects that do not exist yet. The app renders
"score not available" / "no recording yet" instead of erroring, so every screen is usable before
any media is uploaded.

## Connecting the app

The app reads its credentials from `--dart-define`, so no secrets are committed:

```powershell
flutter run -d chrome `
  --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
```

Use the **anon** key only. The `service_role` key bypasses all RLS and must never ship in a
client app — it belongs only in the importer, run from your own machine.

On the development machine `run_web.ps1` in the project root already holds these values; it is
gitignored.
