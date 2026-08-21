-- ============================================================================
-- NOAH SongBook — 02_functions.sql
-- Access-control helpers used by every RLS policy in 03_policies.sql.
--
-- WHY SECURITY DEFINER: these functions read public.profile, and they are
-- called FROM the RLS policies that protect profile and songbook. A normal
-- (INVOKER) function would re-enter those policies and recurse forever.
-- SECURITY DEFINER runs them as the table owner, bypassing RLS inside the
-- function body only. Each one pins search_path, which is required to make
-- SECURITY DEFINER safe against search_path hijacking.
--
-- NAMING: everything is prefixed app_ because current_role, current_user and
-- friends are reserved in PostgreSQL and cannot be redefined.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Who is calling?
-- ---------------------------------------------------------------------------
create or replace function public.app_current_role()
returns app_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profile where id = auth.uid();
$$;

create or replace function public.app_current_church_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select church_id from public.profile where id = auth.uid();
$$;

create or replace function public.app_current_community_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select community_id from public.profile where id = auth.uid();
$$;

-- Used by the member read policy. A plain subquery against profile would work
-- but would nest an RLS evaluation inside another policy; going through a
-- SECURITY DEFINER helper keeps that flat and predictable.
create or replace function public.app_current_member_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select member_id from public.profile where id = auth.uid();
$$;

-- system_user: full access to every church.
create or replace function public.app_is_system()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.app_current_role() = 'system_user', false);
$$;

-- super_user OR system_user: the "can share and can author" tier.
create or replace function public.app_is_super()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    public.app_current_role() in ('super_user', 'system_user'),
    false
  );
$$;

-- ---------------------------------------------------------------------------
-- Walk a community up to its church, emitting one (scope, target_id) row per
-- ancestor. A share aimed at ANY of these rows grants the community access,
-- which is what makes "share with the whole Eldership" work.
-- ---------------------------------------------------------------------------
create or replace function public.app_community_ancestors(p_community_id uuid)
returns table (scope share_scope, target_id uuid)
language sql
stable
security definer
set search_path = public
as $$
  with chain as (
    select
      c.id  as community_id,
      e.id  as eldership_id,
      o.id  as overseership_id,
      a.id  as apostleship_id,
      a.church_id
    from public.community c
    left join public.eldership    e on e.id = c.eldership_id
    left join public.overseership o on o.id = e.overseership_id
    left join public.apostleship  a on a.id = o.apostleship_id
    where c.id = p_community_id
  )
  select 'community'::share_scope,    community_id    from chain where community_id    is not null
  union all
  select 'eldership'::share_scope,    eldership_id    from chain where eldership_id    is not null
  union all
  select 'overseership'::share_scope, overseership_id from chain where overseership_id is not null
  union all
  select 'apostleship'::share_scope,  apostleship_id  from chain where apostleship_id  is not null
  union all
  select 'church'::share_scope,       church_id       from chain where church_id       is not null;
$$;

-- ---------------------------------------------------------------------------
-- THE central read predicate, in two forms.
--
-- The ROW form takes the songbook's own columns. The songbook table's own SELECT
-- policy must use this one, because the id form re-queries `songbook`: it is
-- STABLE, so within a single statement it sees the pre-statement snapshot, and a
-- row being INSERTed is not in it. That made `insert ... returning` — which is
-- every PostgREST insert asking for the new row back — fail with "new row
-- violates row-level security policy" even for a system_user.
--
-- It is also the cheaper form: no self-join through a SECURITY DEFINER function
-- on a table the planner is already scanning.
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
  -- 1. Public books (the standard hymnal): readable by guests.
  select p_is_public

  -- 2. system_user sees everything, in every church.
  or public.app_is_system()

  -- 3. super_user sees everything inside their own church.
  or (public.app_is_super() and p_church_id = public.app_current_church_id())

  -- 4. A member sees their own community's books.
  or (
    p_owner_community_id is not null
    and p_owner_community_id = public.app_current_community_id()
  )

  -- 5. A member sees books shared with their community or any ancestor.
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

-- The id form: what every OTHER table's policy delegates to, so guest access to
-- the default hymnal still falls out of one rule. It keeps the `deleted_at`
-- filter, because this is the authorisation predicate for a book's CONTENTS —
-- withdrawing a book must stop granting access to its songs, lyrics, recordings
-- and media, even though the tombstone itself still replicates.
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

-- A song is readable when it appears in at least one readable songbook.
-- This is what stops a guest reaching songs that are not in the public hymnal.
--
-- Plus one exception: whoever may AUTHOR a song in a church may read that
-- church's songs regardless of which books they are in. Without it a newly
-- created song is invisible to the super_user who created it, and therefore can
-- never be placed in a songbook — the author cannot see the thing they must
-- select. "Not readable just because it exists" still holds for guests and
-- ordinary members, which is who it was written to stop.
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
-- Write predicates. Authoring, sharing and event management are restricted to
-- super_user (within their own church) and system_user (anywhere).
-- ---------------------------------------------------------------------------
create or replace function public.app_can_write_songbook(p_songbook_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.app_is_system() or (
    public.app_is_super()
    and exists (
      select 1 from public.songbook sb
      where sb.id = p_songbook_id
        and sb.church_id = public.app_current_church_id()
    )
  );
$$;

create or replace function public.app_can_write_song(p_song_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.app_is_system() or (
    public.app_is_super()
    and exists (
      select 1 from public.song s
      where s.id = p_song_id
        -- canonical (church_id is null) songs are system_user territory only
        and s.church_id = public.app_current_church_id()
    )
  );
$$;

-- ---------------------------------------------------------------------------
-- Validate songbook_share.target_id actually exists at the declared scope.
-- target_id is polymorphic, so a plain FK is impossible; this trigger is the
-- substitute. It also blocks sharing across tenant boundaries.
-- ---------------------------------------------------------------------------
create or replace function public.app_validate_songbook_share()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_ok           boolean;
  v_target_church uuid;
begin
  case new.scope
    when 'community' then
      select true, church_id into v_ok, v_target_church
        from public.community where id = new.target_id;
    when 'eldership' then
      select true, church_id into v_ok, v_target_church
        from public.eldership where id = new.target_id;
    when 'overseership' then
      select true, church_id into v_ok, v_target_church
        from public.overseership where id = new.target_id;
    when 'apostleship' then
      select true, church_id into v_ok, v_target_church
        from public.apostleship where id = new.target_id;
    when 'church' then
      select true, id into v_ok, v_target_church
        from public.church where id = new.target_id;
  end case;

  if not coalesce(v_ok, false) then
    raise exception 'songbook_share.target_id % does not exist at scope %',
      new.target_id, new.scope;
  end if;

  -- Cross-tenant sharing must be explicit, so refuse it here.
  if exists (
    select 1 from public.songbook sb
    where sb.id = new.songbook_id
      and sb.church_id is distinct from v_target_church
  ) then
    raise exception
      'cannot share songbook % outside its own church (target church %)',
      new.songbook_id, v_target_church;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_validate_songbook_share on public.songbook_share;
create trigger trg_validate_songbook_share
  before insert or update on public.songbook_share
  for each row execute function public.app_validate_songbook_share();

-- ---------------------------------------------------------------------------
-- Auto-create a profile row when a user signs up, so a fresh login always has
-- a role. Defaults to the least-privileged authenticated tier; church and
-- community come from the sign-up metadata when the app supplies them.
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profile (id, display_name, church_id, community_id, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', new.email),
    nullif(new.raw_user_meta_data ->> 'church_id', '')::uuid,
    nullif(new.raw_user_meta_data ->> 'community_id', '')::uuid,
    'authenticated_user'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Recent Supabase projects refuse a trigger on auth.users with "must be owner
-- of relation users". That is not fatal — AuthRepository.loadProfile() creates
-- the missing profile row from the client after sign-in — but an uncaught error
-- would roll back this ENTIRE script, since the SQL Editor runs it as one
-- transaction. So the failure is caught and reported as a notice.
do $$
begin
  drop trigger if exists on_auth_user_created on auth.users;
  create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();
  raise notice 'auth.users trigger installed: profiles are created on sign-up';
exception
  when others then
    raise notice
      'SKIPPED auth.users trigger (%). Harmless: the app creates the profile row itself.',
      sqlerrm;
end $$;

-- ---------------------------------------------------------------------------
-- OPTIONAL LATER OPTIMISATION — do not enable yet.
--
-- Every policy currently costs one profile lookup. This hook copies role,
-- church_id and community_id into the JWT so the helpers can read them from
-- the token instead of the table. Enable under
--   Dashboard > Authentication > Hooks > Customize Access Token,
-- then rewrite app_current_role/church/community to read
--   auth.jwt() -> 'app_metadata' ->> 'role'
-- with the table lookup kept as a fallback. RLS is fully correct without it.
-- ---------------------------------------------------------------------------
create or replace function public.custom_access_token_hook(p_event jsonb)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_claims  jsonb;
  v_profile record;
begin
  select role, church_id, community_id
    into v_profile
    from public.profile
   where id = (p_event ->> 'user_id')::uuid;

  v_claims := coalesce(p_event -> 'claims', '{}'::jsonb);

  -- `found` is the correct test here: a record IS NOT NULL only when EVERY
  -- field is non-null, so a user with no community would be silently skipped.
  if found then
    -- jsonb_set does not create missing intermediate objects, so app_metadata
    -- has to be materialised before writing nested keys into it.
    v_claims := jsonb_set(
      v_claims, '{app_metadata}',
      coalesce(v_claims -> 'app_metadata', '{}'::jsonb),
      true
    );
    v_claims := jsonb_set(v_claims, '{app_metadata,role}',
                          to_jsonb(v_profile.role::text), true);
    v_claims := jsonb_set(v_claims, '{app_metadata,church_id}',
                          coalesce(to_jsonb(v_profile.church_id::text), 'null'::jsonb), true);
    v_claims := jsonb_set(v_claims, '{app_metadata,community_id}',
                          coalesce(to_jsonb(v_profile.community_id::text), 'null'::jsonb), true);
  end if;

  return jsonb_set(p_event, '{claims}', v_claims, true);
end;
$$;
