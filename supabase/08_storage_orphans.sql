-- ============================================================================
-- NOAH SongBook — 08_storage_orphans.sql
--
-- Fixes a defect found by uploading real media: an object nobody points at
-- becomes permanently unmanageable.
--
-- `song_media_read` grants access only when some song row names the object:
--
--     exists (select 1 from song s where s.score_pdf_url = storage.objects.name ...)
--
-- That is exactly right for guests and members — it is what stops a private
-- choir book's recordings being reached by guessing paths. But it means an
-- object that no row names is invisible to EVERYONE, including a system
-- administrator. It cannot be listed, signed, or deleted through the API, and
-- deleting requires finding it first, so it occupies storage forever.
--
-- Orphans are routine: a song is deleted, a path is corrected, an upload is
-- retried under a better name. There has to be a way to clear them up.
--
-- The bypass is `system_user` ONLY. A super_user is scoped to one church, and an
-- orphan belongs to no church by definition, so granting them blanket read of
-- the bucket would let a super_user in one church read another church's media by
-- guessing object names — which is the very thing these policies exist to stop.
--
-- Folded into 05_storage.sql; this file is for a project that already has it.
-- Re-runnable.
-- ============================================================================

set search_path = public, extensions;

drop policy if exists song_media_read on storage.objects;

create policy song_media_read on storage.objects
  for select to anon, authenticated
  using (
    bucket_id = 'song-media'
    and (
      -- A system administrator can see the whole bucket, so orphans can be
      -- found and removed. Delete already allows super_user and system_user;
      -- what blocked it was being unable to SELECT the row in order to act.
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

do $$
begin
  raise notice 'storage read policy now lets a system_user manage orphaned objects';
end $$;
