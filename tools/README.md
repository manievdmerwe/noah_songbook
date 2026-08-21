# Developer tools

Two command-line tools, run from a trusted machine:

- **[`import_songs.dart`](import_songs.dart)** — loads real hymn words from a spreadsheet.
- **[`upload_media.dart`](upload_media.dart)** — uploads scanned scores and voice recordings.

Both share the same habits: they sign in as a real account and are bound by RLS (there is no
`service_role` key anywhere in either), and **neither writes anything unless given `--apply`**.
`--help` lists every option.

---

# Lyrics importer

Loads real hymn words from a spreadsheet into Supabase, replacing the placeholder
text that `supabase/04_seed.sql` inserts.

```powershell
$env:SUPABASE_URL      = 'https://YOUR-PROJECT.supabase.co'
$env:SUPABASE_ANON_KEY = 'YOUR-ANON-KEY'
$env:IMPORTER_EMAIL    = 'admin@example.com'
$env:IMPORTER_PASSWORD = 'NoahTest#2026'

dart run tools/import_songs.dart --file lyrics.csv            # report only
dart run tools/import_songs.dart --file lyrics.csv --apply    # write
```

`--help` lists every option. [`lyrics_template.csv`](lyrics_template.csv) is a starting point:
open it in Excel, replace the placeholders in angle brackets with the words from your hymnal,
and add rows.

## It does not write unless you say `--apply`

Without `--apply` it signs in, works out every change and prints it, then exits having written
nothing. Read that report before applying. The words a congregation sings from are not
something to overwrite by accident.

It signs in as a real account and lets RLS decide what may be written — there is no
`service_role` key anywhere in this tool. The standard hymnal's songs are *canonical*
(`church_id is null`), and only a `system_user` may write those, so use the system
administrator account for the hymnal. A `super_user` can import their own church's songs.

## The sheet

One row per **line of lyric** — the same grain as the `lyric_line` table. Column order and
capitalisation do not matter, and common aliases are accepted (`song`/`title`, `verse`/`stanza`,
`lyric`/`text`).

| Column | Required | Notes |
|---|---|---|
| `title` or `number` | yes | which song the row belongs to. `number` is the song's canonical number and is the safer key — see *ambiguity* below |
| `language` | yes | BCP-47 code. This project has `af`, `de`, `en`, `st`, `zu`; anything else must be added to `public.language` first |
| `stanza` | no | a number, or `R`/`ref`/`refrain`/`chorus`/`koor` for the chorus. Defaults to 1 |
| `text` | yes | the words |
| `line` | no | position within the stanza. Omit it and file order is used, which is usually what you want |
| `refrain` | no | `true`/`yes`/`1` to mark a refrain without moving it to stanza 0 |
| `key`, `tempo`, `time`, `category`, `genre` | no | song metadata, read from whichever row supplies it |
| `book`, `number_in_book` | no | attach the song to a songbook with its number in that book |

A refrain marked `R` is stored as **stanza 0 with `is_refrain`**, which is the convention the app
renders after each verse (`docs/DATA_MODEL.md` §2.6). A row with no `text` but with metadata
contributes the metadata only — it is not an empty lyric line.

Saved as CSV from Excel, `,` `;` tab and `|` are all detected automatically, along with a UTF-8
BOM and CRLF endings. A semicolon export from a comma-decimal locale needs no flag.

### Ambiguity

Matching is by `number` first, then by title. If a title matches more than one song — two
churches may each have a hymn of that name — the import stops and lists them rather than
guessing, unless exactly one of them is canonical. Add a `number` column to remove the doubt.

## What it does to existing words

**The sheet is authoritative for the languages it mentions.** For each song, in each language
present in the file:

- a line that is new is inserted;
- a line whose words changed is updated;
- a line already correct is left alone;
- **a line in the database but absent from the sheet is soft-deleted.**

That last one is the one to watch. Importing a sheet containing only stanza 1 will remove
stanzas 2 and 3 — the dry run says exactly how many, so a number larger than you expected is a
sign the sheet is incomplete. Removal is a soft delete (`deleted_at`), so it replicates to
offline devices instead of leaving a withdrawn verse on someone's phone forever, and
re-importing the line brings it back.

Languages *not* in the sheet are untouched, so importing only the Afrikaans words cannot
disturb the English.

Re-running the same sheet writes nothing. Songbooks named in `book` must already exist;
a missing one is reported and its placement skipped, because a songbook has an owner and a type
and should not appear as a side effect of an import.

## Verified

Against the live project: create, insert, no-op re-run, edit, soft-delete on removal, and
revival of a removed line — plus the guards for unknown languages, unmatched songs and
ambiguous titles. The parsing and validation are covered by `test/csv_reader_test.dart` and
`test/lyric_import_test.dart`, which need no network.

---

# Media uploader

Puts scanned scores and voice recordings into the private `song-media` bucket and points the
database at them.

```powershell
dart run tools/upload_media.dart --dir media            # report only
dart run tools/upload_media.dart --dir media --apply    # upload
```

## Naming

The song's **canonical number** leads the filename, or the folder containing it:

```
media/scores/1.pdf                   -> song #1's score
media/scores/001 Amazing Grace.pdf   -> song #1's score
media/audio/1-full.mp3               -> song #1, "full" voice
media/audio/1 soprano.mp3            -> song #1, soprano
media/audio/001/tenor.mp3            -> song #1, tenor
```

An mp3 with no voice in its name is taken as **`full`** — the accompaniment a community with no
organist plays over the PA, which is the reason the recordings exist at all. Anything else must
match a `voice_part` code (`soprano`, `alto`, `tenor`, `bass`, `full`, `accompaniment`).

Objects are stored as `scores/<slug>.pdf` and `audio/<slug>/<voice>.mp3`, matching what the seed
recorded. Where a song already names its object, **that name is kept**, so re-uploading a
corrected scan never orphans a path a device has already cached.

Files whose number matches no song, whose voice is unknown, or which exceed the bucket's 50 MB
limit stop the run with a list — `--skip-problems` uploads the rest instead. An object already
present with the same size is skipped unless you pass `--force`. Re-running uploads nothing.

`duration_ms` on `song_voice` is left null: reading it would mean parsing MP3 frame headers, and
the app treats a null duration as "unknown" rather than showing a wrong one.

## Orphans

An object that no song points at is invisible to guests and members by design — that is what
stops a private choir book's recordings being reached by guessing paths. It also used to be
invisible to *everyone*, so a corrected path or a deleted song left storage occupied with
nothing able to list, sign or delete it. `supabase/08_storage_orphans.sql` gives a
`system_user` (only) sight of the whole bucket, which is what makes this work:

```powershell
dart run tools/upload_media.dart --orphans
dart run tools/upload_media.dart --orphans --delete-orphans --apply
```

A `super_user` deliberately cannot do this: they are scoped to one church, an orphan belongs to
none, and reading the whole bucket would let them see another church's media.

## Verified

Against the live project: upload, a second run correctly skipping all four objects, the
unmatched-number guard, and the storage policies themselves — a guest can sign *and fetch* the
public hymnal's score but cannot upload, while a song in a private choir book is signable by
that community and refused to a guest, to a member of another community, and only granted to a
system administrator.
