-- ============================================================================
-- NOAH SongBook — 09_sunbeam_community.sql
-- Creates a community, puts manie@sunbeamis.co.za in it, and gives it a
-- community choir book of its own.
--
-- Run AFTER 06_test_users.sql, in the Supabase SQL Editor. Re-runnable.
--
-- WHY A NEW COMMUNITY RATHER THAN REUSING BETHLEHEM:
-- Bethlehem already owns a choir book and is on the receiving end of the
-- eldership share 04_seed.sql creates. Joining it would hand this account three
-- books at once, so "can he see it?" would stop being a clean answer about the
-- new one. A community of its own starts from nothing.
--
-- HOW THE ACCOUNT COMES TO SEE THE BOOK:
-- app_can_read_songbook grants a plain authenticated_user access when
--
--     owner_community_id = app_current_community_id()
--
-- which reads profile.community_id for auth.uid(). So the single fact that
-- matters is the profile row below; no share is needed for a community's own
-- book. app_can_read_song then follows songbook_song, so whatever is added to
-- this book becomes visible through it.
--
-- The profile UPDATE works here because app_guard_profile_update lets a session
-- with no JWT through — the SQL editor, psql and service_role already hold full
-- database access. Through the app, only a system_user could do this.
-- ============================================================================

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- Refuse to run rather than half-run: every statement below depends on the
-- account existing, and an account that signed up under a different address
-- would otherwise leave a community and a book with no member.
-- ---------------------------------------------------------------------------
do $$
begin
  if not exists (
    select 1 from auth.users where lower(email) = 'manie@sunbeamis.co.za'
  ) then
    raise exception
      'no auth.users row for manie@sunbeamis.co.za. Register through the '
      'app''s sign-up screen first, then re-run this script.';
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- 1. The community. Under the same church and eldership as the seeded two, so
--    the existing hierarchy stays coherent and eldership-scoped shares could
--    reach it later.
-- ---------------------------------------------------------------------------
insert into public.community (id, church_id, eldership_id, friendly_name, address)
values (
  '55555555-5555-5555-5555-555555555553',
  '11111111-1111-1111-1111-111111111111',  -- NOAH Church
  '44444444-4444-4444-4444-444444444444',  -- Pretoria Eldership
  'Sunbeam Community',
  null
)
on conflict (id) do update
  set friendly_name = excluded.friendly_name,
      deleted_at    = null;

-- The profile row is normally created by the auth.users trigger. This covers
-- the case where it was not, so the UPDATE below always has a row to hit.
insert into public.profile (id, display_name)
select u.id, coalesce(u.raw_user_meta_data ->> 'display_name', u.email)
from auth.users u
where lower(u.email) = 'manie@sunbeamis.co.za'
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- 2. Membership. role is left alone: the account is already an
--    authenticated_user and this is deliberately testing what an ordinary
--    member sees, not what an administrator can reach.
--
--    church_id is set as well as community_id. A member with a community but
--    no church is a state nothing else in the schema expects, and
--    app_can_read_songbook's super_user branch reads church_id directly.
-- ---------------------------------------------------------------------------
update public.profile set
  church_id    = '11111111-1111-1111-1111-111111111111',
  community_id = '55555555-5555-5555-5555-555555555553',
  display_name = coalesce(display_name, 'Manie van der Merwe')
where id = (
  select id from auth.users where lower(email) = 'manie@sunbeamis.co.za'
);

-- ---------------------------------------------------------------------------
-- 3. The book. Private and not a hymnal: visibility comes from owning it, which
--    is the path being tested. is_public would make it readable by guests too
--    and prove nothing about community membership.
-- ---------------------------------------------------------------------------
insert into public.songbook
  (id, church_id, songbook_type_id, owner_community_id,
   friendly_name, description, is_public, is_default_hymnal)
select
  'b0000000-0000-0000-0000-00000000000d',
  '11111111-1111-1111-1111-111111111111',
  st.id,
  '55555555-5555-5555-5555-555555555553',
  'Sunbeam Choir Book',
  'Sunbeam Community repertoire.',
  false,
  false
from public.songbook_type st where st.code = 'community_choir'
on conflict (id) do update
  set owner_community_id = excluded.owner_community_id,
      friendly_name      = excluded.friendly_name,
      deleted_at         = null;

-- ---------------------------------------------------------------------------
-- What you should see: one row, the account tied to Sunbeam Community, owning
-- the new book.
-- ---------------------------------------------------------------------------
select u.email, p.role, c.friendly_name as community, sb.friendly_name as songbook
from public.profile p
join auth.users u        on u.id = p.id
join public.community c  on c.id = p.community_id
join public.songbook sb  on sb.owner_community_id = c.id
where lower(u.email) = 'manie@sunbeamis.co.za';

do $$
declare
  v_community uuid;
begin
  select community_id into v_community
  from public.profile
  where id = (select id from auth.users
              where lower(email) = 'manie@sunbeamis.co.za');

  assert v_community = '55555555-5555-5555-5555-555555555553',
    format('profile.community_id is %s, expected the Sunbeam Community',
           coalesce(v_community::text, 'null'));

  assert exists (
    select 1 from public.songbook
    where id = 'b0000000-0000-0000-0000-00000000000d'
      and owner_community_id = '55555555-5555-5555-5555-555555555553'
      and deleted_at is null
  ), 'Sunbeam Choir Book is missing or not owned by the Sunbeam Community';

  raise notice
    'ready: manie@sunbeamis.co.za is in Sunbeam Community and owns Sunbeam '
    'Choir Book (empty — add songs with the query in the comment below)';
end $$;

-- ---------------------------------------------------------------------------
-- Adding songs later. number_in_book is this book's own numbering and is
-- independent of canonical_number, which is the whole reason it lives on this
-- join table. The partial unique index means a number may be used once per
-- book, so renumber rather than duplicate.
--
--   insert into public.songbook_song (songbook_id, song_id, number_in_book, position)
--   select 'b0000000-0000-0000-0000-00000000000d', s.id, 1, 1
--   from public.song s where s.canonical_number = 6 and s.church_id is null
--   on conflict (songbook_id, song_id) do update
--     set number_in_book = excluded.number_in_book, deleted_at = null;
--
-- ---------------------------------------------------------------------------
