-- ============================================================================
-- NOAH SongBook — 03_policies.sql
-- Row Level Security for every table.
--
-- Role matrix
--   anon (guest)        read: public songbooks (the standard hymnal) + their
--                             songs/lyrics/voices + the global lookups
--                       write: nothing
--   authenticated_user  read: public + own community's books + books shared to
--                             their community or any ancestor node
--                       write: nothing (own profile display fields only)
--   super_user          read: everything in their own church
--                       write: songs, songbooks, shares, events in that church
--   system_user         read/write: everything, every church
--
-- Guests are the Postgres `anon` role — there is no stored "guest" row.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Enable RLS everywhere. Without this, policies are inert.
-- ---------------------------------------------------------------------------
do $$
declare
  r record;
begin
  for r in
    select c.relname
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r'
  loop
    execute format('alter table public.%I enable row level security', r.relname);
  end loop;
  -- Deliberately NOT using FORCE ROW LEVEL SECURITY: that would subject the
  -- table owner to these policies too, which would block 04_seed.sql (it runs
  -- as the owner) and every legitimate admin/import operation. To exercise the
  -- policies as a real user instead, impersonate a role — see the test
  -- snippets at the bottom of this file.
end $$;

-- Drop any previous policies so this script is re-runnable.
do $$
declare
  r record;
begin
  for r in
    select schemaname, tablename, policyname
    from pg_policies where schemaname = 'public'
  loop
    execute format('drop policy if exists %I on public.%I',
                   r.policyname, r.tablename);
  end loop;
end $$;

-- ===========================================================================
-- GLOBAL LOOKUPS — readable by everyone, including guests, because the
-- language dropdown and voice selector must render before login.
-- ===========================================================================
create policy lookup_read_all on public.language
  for select to anon, authenticated using (true);
create policy lookup_write_system on public.language
  for all to authenticated using (public.app_is_system()) with check (public.app_is_system());

create policy lookup_read_all on public.songbook_type
  for select to anon, authenticated using (true);
create policy lookup_write_system on public.songbook_type
  for all to authenticated using (public.app_is_system()) with check (public.app_is_system());

create policy lookup_read_all on public.voice_part
  for select to anon, authenticated using (true);
create policy lookup_write_system on public.voice_part
  for all to authenticated using (public.app_is_system()) with check (public.app_is_system());

create policy lookup_read_all on public.choir_type
  for select to anon, authenticated using (true);
create policy lookup_write_system on public.choir_type
  for all to authenticated using (public.app_is_system()) with check (public.app_is_system());

-- ===========================================================================
-- TENANT + HIERARCHY
-- Readable by signed-in users within their own church; super_user needs these
-- to pick a share target, so no extra role gate on read.
-- ===========================================================================
create policy church_read_own on public.church
  for select to authenticated
  using (public.app_is_system() or id = public.app_current_church_id());
create policy church_write_system on public.church
  for all to authenticated
  using (public.app_is_system()) with check (public.app_is_system());

-- Same shape for every level of the hierarchy.
do $$
declare
  t text;
begin
  foreach t in array array[
    'apostleship', 'overseership', 'eldership',
    'community', 'priestship', 'house_priestship'
  ]
  loop
    execute format($f$
      create policy hierarchy_read_own_church on public.%I
        for select to authenticated
        using (
          public.app_is_system()
          or church_id = public.app_current_church_id()
        );
    $f$, t);

    execute format($f$
      create policy hierarchy_write_super on public.%I
        for all to authenticated
        using (
          public.app_is_system()
          or (public.app_is_super() and church_id = public.app_current_church_id())
        )
        with check (
          public.app_is_system()
          or (public.app_is_super() and church_id = public.app_current_church_id())
        );
    $f$, t);
  end loop;
end $$;

-- Member records hold PII (identity number, birth date, address), so ordinary
-- users may only see the member row they are personally linked to.
create policy member_read_scoped on public.member
  for select to authenticated
  using (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
    or id = public.app_current_member_id()
  );

create policy member_write_super on public.member
  for all to authenticated
  using (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  )
  with check (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

create policy gift_read_scoped on public.spiritual_gift_lookup
  for select to authenticated
  using (
    public.app_is_system()
    or church_id is null
    or church_id = public.app_current_church_id()
  );
create policy gift_write_super on public.spiritual_gift_lookup
  for all to authenticated
  using (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  )
  with check (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

-- ===========================================================================
-- SONGBOOKS — the heart of the model. Guests reach the standard hymnal here.
-- ===========================================================================
-- The ROW form, not app_can_read_songbook(id): the id form re-queries this very
-- table and is STABLE, so it cannot see a row being inserted in the same
-- statement, which broke every `insert ... returning`.
--
-- Deliberately no `deleted_at is null` here. Soft delete exists so removals
-- replicate to offline clients (docs/DATA_MODEL.md §6), and a tombstone the
-- client cannot read is a tombstone that never arrives — the withdrawn book
-- would sit on the device forever. The client filters deleted_at itself, and the
-- book's CONTENTS stop being readable because app_can_read_songbook, which every
-- other policy uses, still requires deleted_at is null.
create policy songbook_read on public.songbook
  for select to anon, authenticated
  using (
    public.app_can_read_songbook_row(id, is_public, church_id, owner_community_id)
  );

create policy songbook_insert on public.songbook
  for insert to authenticated
  with check (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

create policy songbook_update on public.songbook
  for update to authenticated
  using (public.app_can_write_songbook(id))
  with check (public.app_can_write_songbook(id));

create policy songbook_delete on public.songbook
  for delete to authenticated
  using (public.app_can_write_songbook(id));

-- The songbook -> song join (carries number_in_book).
create policy songbook_song_read on public.songbook_song
  for select to anon, authenticated
  using (public.app_can_read_songbook(songbook_id));

create policy songbook_song_write on public.songbook_song
  for all to authenticated
  using (public.app_can_write_songbook(songbook_id))
  with check (public.app_can_write_songbook(songbook_id));

-- ---------------------------------------------------------------------------
-- SHARING — restricted to super_user / system_user, per the requirements.
-- app_can_write_songbook is exactly that test, so write access here is the
-- same predicate used for editing the book itself.
-- ---------------------------------------------------------------------------
create policy share_read on public.songbook_share
  for select to authenticated
  using (public.app_can_read_songbook(songbook_id) or public.app_is_super());

create policy share_write_super on public.songbook_share
  for all to authenticated
  using (public.app_can_write_songbook(songbook_id))
  with check (public.app_can_write_songbook(songbook_id));

-- ===========================================================================
-- SONGS / LYRICS / RECORDINGS
-- All three delegate to app_can_read_song, which resolves to "appears in at
-- least one songbook I may read".
-- ===========================================================================
-- The second clause reads the row's own church_id rather than going through
-- app_can_read_song, for the same reason songbook_read does: a function that
-- re-queries this table cannot see the row being inserted, so `insert ...
-- returning` would fail for the very user allowed to author it.
create policy song_read on public.song
  for select to anon, authenticated
  using (
    public.app_can_read_song(id)
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

create policy song_insert on public.song
  for insert to authenticated
  with check (
    -- canonical songs (church_id is null) are system_user territory
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

create policy song_update on public.song
  for update to authenticated
  using (public.app_can_write_song(id))
  with check (public.app_can_write_song(id));

create policy song_delete on public.song
  for delete to authenticated
  using (public.app_can_write_song(id));

create policy lyric_read on public.lyric_line
  for select to anon, authenticated
  using (public.app_can_read_song(song_id));

create policy lyric_write on public.lyric_line
  for all to authenticated
  using (public.app_can_write_song(song_id))
  with check (public.app_can_write_song(song_id));

create policy voice_read on public.song_voice
  for select to anon, authenticated
  using (public.app_can_read_song(song_id));

create policy voice_write on public.song_voice
  for all to authenticated
  using (public.app_can_write_song(song_id))
  with check (public.app_can_write_song(song_id));

-- ===========================================================================
-- EVENTS — creation restricted to super_user / system_user.
-- ===========================================================================
create policy event_read_own_church on public.event
  for select to authenticated
  using (
    public.app_is_system()
    or church_id = public.app_current_church_id()
  );

create policy event_write_super on public.event
  for all to authenticated
  using (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  )
  with check (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

create policy event_songbook_read on public.event_songbook
  for select to authenticated
  using (
    exists (
      select 1 from public.event e
      where e.id = event_id
        and (public.app_is_system() or e.church_id = public.app_current_church_id())
    )
  );

create policy event_songbook_write on public.event_songbook
  for all to authenticated
  using (
    exists (
      select 1 from public.event e
      where e.id = event_id
        and (
          public.app_is_system()
          or (public.app_is_super() and e.church_id = public.app_current_church_id())
        )
    )
  )
  with check (
    exists (
      select 1 from public.event e
      where e.id = event_id
        and (
          public.app_is_system()
          or (public.app_is_super() and e.church_id = public.app_current_church_id())
        )
    )
  );

-- ===========================================================================
-- CHOIRS
-- ===========================================================================
create policy choir_read_own_church on public.choir
  for select to authenticated
  using (
    public.app_is_system()
    or church_id = public.app_current_church_id()
  );

create policy choir_write_super on public.choir
  for all to authenticated
  using (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  )
  with check (
    public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

-- ===========================================================================
-- PROFILES
-- ===========================================================================
create policy profile_read_self on public.profile
  for select to authenticated
  using (
    id = auth.uid()
    or public.app_is_system()
    or (public.app_is_super() and church_id = public.app_current_church_id())
  );

-- A user may update their own row. Column-level restriction is not expressible
-- in RLS, so the privilege-escalation guard below enforces which columns.
create policy profile_update_self on public.profile
  for update to authenticated
  using (id = auth.uid() or public.app_is_system())
  with check (id = auth.uid() or public.app_is_system());

create policy profile_insert_self on public.profile
  for insert to authenticated
  with check (id = auth.uid() or public.app_is_system());

-- ---------------------------------------------------------------------------
-- PRIVILEGE-ESCALATION GUARD
-- Without this, profile_update_self would let any user set their own
-- role = 'system_user' and take over every church. Only system_user may change
-- role, church_id, community_id or member_id.
-- ---------------------------------------------------------------------------
create or replace function public.app_guard_profile_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- A session with no JWT is not a client. It is the SQL editor, psql, or the
  -- service_role key — all already trusted with the whole database — and
  -- onboarding has to happen there, because the FIRST system_user cannot be
  -- created by a system_user. `anon` cannot slip through this exemption: it has
  -- neither UPDATE privilege on profile nor an update policy, so it never
  -- reaches this trigger, and every `authenticated` request carries a `sub`.
  if auth.uid() is null or public.app_is_system() then
    return new;
  end if;

  if new.role         is distinct from old.role
     or new.church_id    is distinct from old.church_id
     or new.community_id is distinct from old.community_id
     or new.member_id    is distinct from old.member_id
  then
    raise exception
      'not permitted: role, church_id, community_id and member_id may only be changed by a system_user';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_guard_profile_update on public.profile;
create trigger trg_guard_profile_update
  before update on public.profile
  for each row execute function public.app_guard_profile_update();

-- ===========================================================================
-- GRANTS
-- RLS decides which ROWS are visible; grants decide whether the role may touch
-- the table at all. Supabase sets sensible defaults, but being explicit means
-- this script produces the same result on a non-Supabase Postgres too.
-- ===========================================================================
grant usage on schema public to anon, authenticated;

-- Guests: read-only, and only on the tables the app actually reads.
grant select on
  public.songbook, public.songbook_song, public.song,
  public.lyric_line, public.song_voice,
  public.language, public.songbook_type, public.voice_part, public.choir_type
to anon;

grant select, insert, update, delete on all tables in schema public to authenticated;

-- Defence in depth: even if a policy were mis-written, anon cannot write.
revoke insert, update, delete on all tables in schema public from anon;

grant execute on all functions in schema public to anon, authenticated;

-- ...except the access-token hook. It is SECURITY DEFINER and takes a user_id
-- in its payload, so a caller granted EXECUTE could read ANY user's role,
-- church and community by uuid. Only the auth service ever needs to call it.
--
-- The trigger functions (set_updated_at, handle_new_user, app_guard_profile_update,
-- app_validate_songbook_share) are deliberately left granted: PostgreSQL checks
-- EXECUTE when a trigger is CREATED, and calling one directly just raises
-- "trigger functions can only be called as triggers".
-- PUBLIC must be named explicitly: PostgreSQL grants EXECUTE on every new
-- function to PUBLIC by default, so revoking from anon and authenticated alone
-- leaves the function callable by exactly the roles it was revoked from.
revoke execute on function public.custom_access_token_hook(jsonb)
  from public, anon, authenticated;

do $$
begin
  if exists (select 1 from pg_roles where rolname = 'supabase_auth_admin') then
    grant execute on function public.custom_access_token_hook(jsonb)
      to supabase_auth_admin;
  end if;
end $$;

-- ===========================================================================
-- POLICY TEST SNIPPETS
-- Paste one block at a time into the SQL editor. Each runs inside a
-- transaction that is rolled back, so nothing is left behind.
-- ===========================================================================

-- 1. GUEST: must see exactly the public hymnal, and nothing else.
/*
begin;
  set local role anon;
  select count(*) as visible_songbooks from public.songbook;   -- expect 1
  select friendly_name, is_public, is_default_hymnal from public.songbook;
  select count(*) as visible_songs from public.song;           -- expect 10
  -- must fail with "permission denied":
  -- insert into public.songbook(church_id, songbook_type_id, friendly_name)
  --   values (gen_random_uuid(), gen_random_uuid(), 'hack');
rollback;
*/

-- 2. AUTHENTICATED MEMBER of Bethlehem: public + own community + shared books.
--    Replace the uuid with a real profile id from public.profile.
/*
begin;
  set local role authenticated;
  set local request.jwt.claims to '{"sub":"00000000-0000-0000-0000-000000000001","role":"authenticated"}';
  select public.app_current_role(), public.app_current_community_id();
  select friendly_name from public.songbook order by friendly_name;
  -- must fail (only super_user/system_user may share):
  -- insert into public.songbook_share(songbook_id, scope, target_id)
  --   select id, 'community', gen_random_uuid() from public.songbook limit 1;
rollback;
*/

-- 3. SUPER_USER: everything in their own church, nothing from another church.
/*
begin;
  set local role authenticated;
  set local request.jwt.claims to '{"sub":"00000000-0000-0000-0000-000000000002","role":"authenticated"}';
  select count(*) from public.songbook;               -- all books in own church
  select count(*) from public.songbook
    where church_id <> public.app_current_church_id(); -- expect 0
rollback;
*/

-- 4. PRIVILEGE ESCALATION: a normal user must not be able to promote itself.
/*
begin;
  set local role authenticated;
  set local request.jwt.claims to '{"sub":"00000000-0000-0000-0000-000000000001","role":"authenticated"}';
  -- must raise "not permitted: role, church_id, ... system_user":
  update public.profile set role = 'system_user' where id = auth.uid();
rollback;
*/
