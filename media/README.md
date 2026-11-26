# media/

Staging folder for [`tools/upload_media.dart`](../tools/upload_media.dart). Put the scanned
scores and voice recordings here, then upload them:

```powershell
dart run tools/upload_media.dart --dir media                    # report only
dart run tools/upload_media.dart --dir media --apply            # upload
```

Everything in here except this README is gitignored. Scans and recordings are large binaries
that belong in the `song-media` bucket, not in git history.

> `song-media` is the **bucket** the files are uploaded *into*. It is hard-coded in the tool and
> is never passed on the command line — `--dir` is this folder, on your own machine.

## Naming

Files are matched to songs by the song's **canonical number**, taken from the start of the
filename or of the containing folder. Nothing else is used — not the title, not the folder
name beyond its leading number.

```
media/
  scores/
    1.pdf                              -> song #1's score
    007 Daar is geen land.pdf          -> song #7's score
  audio/
    1-full.mp3                         -> song #1, "full"
    1 soprano.mp3                      -> song #1, soprano
    007/tenor.mp3                      -> song #7, tenor
```

- Leading zeros are fine; `1`, `01` and `001` all mean song 1.
- An `.mp3` with no voice in its name is taken as `full` — the accompaniment a community with
  no organist plays over the PA.
- Voice names come from `public.voice_part`: `soprano`, `alto`, `tenor`, `bass`, `full`,
  `accompaniment`. Anything else is reported rather than guessed at.
- Only `.pdf` and `.mp3` are read; everything else is ignored and counted.
- 50 MB per file, matching `file_size_limit` in [`supabase/05_storage.sql`](../supabase/05_storage.sql).

## The number is the canonical number, not the number in the book

`canonical_number` lives on `song`. The number the app displays comes from
`songbook_song.number_in_book`, which is deliberately separate — the same hymn is #42 in the
hymnal and #7 in a choir book. Name files after the canonical number. Check it with:

```sql
select canonical_number, title from public.song
where church_id is null and deleted_at is null
order by canonical_number;
```

## Run it as the system administrator

Canonical hymnal songs are `church_id is null`, which only a `system_user` may write. A
`super_user` also can't usefully list the bucket — the storage read policy only exposes objects
some song already points at, so the "already uploaded" check silently finds nothing and every
run re-uploads.

## Afterwards

```powershell
dart run tools/upload_media.dart --orphans    # objects no song points at
```

Correcting a path or deleting a song leaves the old object behind. This lists them;
`--orphans --delete-orphans --apply` removes them. Requires `supabase/08_storage_orphans.sql`
and a `system_user`.
