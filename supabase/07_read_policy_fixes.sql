-- ============================================================================
-- NOAH SongBook — 07_read_policy_fixes.sql
--
-- Fixes three defects found by exercising the live project as each role. All
-- three are already folded into 02_functions.sql and 03_policies.sql (and so
-- into all_in_one.sql); this file exists so an already-applied project can be
-- brought up to date without re-running everything. Re-runnable.
--
-- 1. INSERT ... RETURNING was refused on `songbook` and `song`, for every role
--    including system_user, with "new row violates row-level security policy".
--    The row passed WITH CHECK; what failed was the SELECT policy on the row
--    being returned. Both policies delegated to a STABLE SECURITY DEFINER
--    function that re-queries the same table, and within one statement such a
--    function sees the pre-statement snapshot — where the new row is absent.
--    Every PostgREST insert asks for the row back by default, so creating a
--    songbook was impossible through the API.
--
-- 2. A song authored by a super_user was invisible to that super_user: a song
--    was readable only via a songbook containing it, so a newly created song
--    could never be selected in order to be placed in one.
--
-- 3. Soft-deleted songbooks were unreadable, so the tombstone never reached
--    offline clients and a withdrawn book stayed on the device forever —
--    defeating the point of soft delete (docs/DATA_MODEL.md §6).
-- ============================================================================

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- (1) and (3): the read predicate, split into a row form and an id form.
-- ---------------------------------------------------------------------------
create or replace function public.app_can_read_songbook_row(
  p_songbook_id        uuid,
  p_is_public          boolean,
  p_church_id          uuid,
  p_owner_community_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select p_is_public
  or public.app_is_system()
  or (public.app_is_super() and p_church_id = public.app_current_church_id())
  or (
    p_owner_community_id is not null
    and p_owner_community_id = public.app_current_community_id()
  )
  or exists (
    select 1
    from public.songbook_share s
    join public.app_community_ancestors(public.app_current_community_id()) anc
      on anc.scope = s.scope
     and anc.target_id = s.target_id
    where s.songbook_id = p_songbook_id
      and s.revoked_at is null
  );
$$;

-- Keeps `deleted_at is null`: this is the authorisation predicate for a book's
-- CONTENTS, so withdrawing a book still revokes access to its songs and media.
create or replace function public.app_can_read_songbook(p_songbook_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.songbook sb
    where sb.id = p_songbook_id
      and sb.deleted_at is null
      and public.app_can_read_songbook_row(
            sb.id, sb.is_public, sb.church_id, sb.owner_community_id)
  );
$$;

-- ---------------------------------------------------------------------------
-- (2): an author may read their own church's songs, in or out of a songbook.
-- ---------------------------------------------------------------------------
create or replace function public.app_can_read_song(p_song_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.app_is_system()
  or exists (
    select 1
    from public.song s
    where s.id = p_song_id
      and s.church_id is not null
      and public.app_is_super()
      and s.church_id = public.app_current_church_id()
  )
  or exists (
    select 1
    from public.songbook_song ss
    where ss.song_id = p_song_id
      and ss.deleted_at is null
      and public.app_can_read_songbook(ss.songbook_id)
  );
$$;

-- ---------------------------------------------------------------------------
-- The two policies that must read the row's own columns.
-- ---------------------------------------------------------------------------
drop policy if exists songbook_read on public.songbook;
create policy songbook_read on public.songbook
  for select to anon, authenticated
  using (
    public.app_can_read_songbook_row(id, is_public, church_id, owner_community_id)
  );

drop policy if exists song_read on public.song;
create policy song_read on public.song
  for select to anon, authenticated
  using (
    public.app_can_read_song(id)
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

-- The new function is created fresh, so it needs the same grant the others got.
-- EXECUTE also goes to PUBLIC by default; that is what the policies rely on.
grant execute on function
  public.app_can_read_songbook_row(uuid, boolean, uuid, uuid)
  to anon, authenticated;

do $$
begin
  raise notice 'read policy fixes applied';
end $$;
