-- ============================================================================
-- NOAH SongBook — 05_storage.sql
-- Storage bucket for scanned scores (PDF) and recordings (MP3).
--
-- DESIGN: one PRIVATE bucket, `song-media`, with two folders:
--     scores/...      -> song.score_pdf_url
--     audio/<slug>/   -> song_voice.mp3_url
--
-- The value stored in song.score_pdf_url / song_voice.mp3_url IS the object
-- name inside this bucket. That convention is what lets the policies below
-- reuse app_can_read_song: media inherits exactly the visibility of the song
-- it belongs to, so a private choir book's recordings are not reachable by URL
-- guessing even though the standard hymnal's are freely available.
--
-- The bucket is private, so the app requests short-lived signed URLs
-- (createSignedUrl) rather than using public URLs. Guests can obtain signed
-- URLs too, but only for media belonging to a song in a public songbook.
-- ============================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'song-media',
  'song-media',
  false,
  52428800,   -- 50 MB per object
  array['application/pdf', 'audio/mpeg', 'audio/mp3', 'image/jpeg', 'image/png']
)
on conflict (id) do update
  set file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- ---------------------------------------------------------------------------
-- Re-runnable: drop our policies before recreating them.
-- ---------------------------------------------------------------------------
drop policy if exists song_media_read        on storage.objects;
drop policy if exists song_media_write_super on storage.objects;
drop policy if exists song_media_update_super on storage.objects;
drop policy if exists song_media_delete_super on storage.objects;

-- ---------------------------------------------------------------------------
-- READ: allowed when this object is the score or a recording of a song the
-- caller is permitted to read.
-- ---------------------------------------------------------------------------
-- The system_user clause is not decoration. Without it, an object that no song
-- row names is invisible to everyone — unlistable, unsignable and therefore
-- undeletable, since deleting requires finding it first — so a corrected path or
-- a deleted song leaves storage occupied forever. The bypass is system_user only:
-- a super_user is scoped to one church and an orphan belongs to none, so letting
-- them read the whole bucket would defeat the isolation these policies provide.
create policy song_media_read on storage.objects
  for select to anon, authenticated
  using (
    bucket_id = 'song-media'
    and (
      public.app_is_system()
      or exists (
        select 1 from public.song s
        where s.score_pdf_url = storage.objects.name
          and public.app_can_read_song(s.id)
      )
      or exists (
        select 1 from public.song_voice sv
        where sv.mp3_url = storage.objects.name
          and public.app_can_read_song(sv.song_id)
      )
    )
  );

-- ---------------------------------------------------------------------------
-- WRITE: super_user / system_user only, matching who may author songs.
--
-- Uploads necessarily happen BEFORE the song/song_voice row can point at the
-- object, so the read predicate cannot be reused here — there would be nothing
-- to match yet. Role alone is the gate for writes.
-- ---------------------------------------------------------------------------
create policy song_media_write_super on storage.objects
  for insert to authenticated
  with check (bucket_id = 'song-media' and public.app_is_super());

create policy song_media_update_super on storage.objects
  for update to authenticated
  using (bucket_id = 'song-media' and public.app_is_super())
  with check (bucket_id = 'song-media' and public.app_is_super());

create policy song_media_delete_super on storage.objects
  for delete to authenticated
  using (bucket_id = 'song-media' and public.app_is_super());
