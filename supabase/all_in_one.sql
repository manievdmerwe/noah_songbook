-- =========================================================================
-- NOAH SongBook - all_in_one.sql   (GENERATED - do not edit by hand)
-- Concatenation of 01_schema, 02_functions, 03_policies, 04_seed, 05_storage.
-- Regenerate with supabase/build_all_in_one.ps1
-- Paste into: Supabase Dashboard > SQL Editor > New query > Run
-- =========================================================================

-- >>>>>>>>>>>>>>>>>>>> BEGIN 01_schema.sql >>>>>>>>>>>>>>>>>>>>
-- ============================================================================
-- NOAH SongBook â€” 01_schema.sql
-- Target: Supabase / PostgreSQL 15+
--
-- Run order:  01_schema.sql -> 02_functions.sql -> 03_policies.sql
--             -> 04_seed.sql -> 05_storage.sql
-- (or paste all_in_one.sql, which concatenates them in that order)
--
-- Tenancy: the CHURCH is the tenant. Every tenant-owned table carries church_id.
-- Soft delete: deleted_at is set instead of DELETE so offline clients can learn
--              about removals during delta sync.
-- Delta sync: every table has updated_at, maintained by a trigger, so clients
--             can pull "where updated_at > last_sync".
-- ============================================================================

create extension if not exists pgcrypto;   -- gen_random_uuid()
create extension if not exists pg_trgm;    -- fuzzy title search

-- Supabase pre-installs extensions into the `extensions` schema, so `if not
-- exists` above is often a no-op and pg_trgm's operator classes are NOT in the
-- default search_path. Without this line, `gin_trgm_ops` below fails to resolve.
-- public stays first, so everything this script creates still lands in public.
set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
-- Note: "guest" is deliberately NOT a value here. An unauthenticated user has
-- no session and therefore no profile row; guest access is expressed purely by
-- the Postgres `anon` role in the RLS policies.
do $$ begin
  create type app_role as enum ('authenticated_user', 'super_user', 'system_user');
exception when duplicate_object then null; end $$;

do $$ begin
  create type event_kind as enum ('standard', 'special');
exception when duplicate_object then null; end $$;

-- The level at which a songbook is shared. 'community' shares with one
-- community; the wider scopes share with every community beneath that node.
do $$ begin
  create type share_scope as enum
    ('community', 'eldership', 'overseership', 'apostleship', 'church');
exception when duplicate_object then null; end $$;

-- ---------------------------------------------------------------------------
-- updated_at maintenance
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ===========================================================================
-- TENANT ROOT
-- ===========================================================================
create table if not exists public.church (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  friendly_name text,
  country       text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz
);

-- ===========================================================================
-- ORGANISATIONAL HIERARCHY
--   church > apostleship > overseership > eldership > community
--          > priestship > house_priestship > member
--
-- NOTE ON CIRCULARITY: every *_responsible_member_id points at member, while
-- member points back at house_priestship. Those columns are therefore created
-- as plain uuid here and promoted to real foreign keys by ALTER TABLE at the
-- bottom of this file, so the script runs top-to-bottom in a single pass.
-- ===========================================================================

create table if not exists public.spiritual_gift_lookup (
  id           uuid primary key default gen_random_uuid(),
  church_id    uuid references public.church(id) on delete cascade, -- null = global
  code         text not null,
  description  text not null,
  level        int,
  requirements text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  deleted_at   timestamptz
);

create table if not exists public.apostleship (
  id                    uuid primary key default gen_random_uuid(),
  church_id             uuid not null references public.church(id) on delete cascade,
  friendly_name         text not null,
  country               text,
  responsible_member_id uuid,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz
);

create table if not exists public.overseership (
  id                    uuid primary key default gen_random_uuid(),
  church_id             uuid not null references public.church(id) on delete cascade,
  apostleship_id        uuid not null references public.apostleship(id) on delete cascade,
  friendly_name         text not null,
  country               text,
  province              text,
  responsible_member_id uuid,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz
);

create table if not exists public.eldership (
  id                    uuid primary key default gen_random_uuid(),
  church_id             uuid not null references public.church(id) on delete cascade,
  overseership_id       uuid not null references public.overseership(id) on delete cascade,
  friendly_name         text not null,
  country               text,
  province              text,
  responsible_member_id uuid,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz
);

create table if not exists public.community (
  id                    uuid primary key default gen_random_uuid(),
  church_id             uuid not null references public.church(id) on delete cascade,
  eldership_id          uuid not null references public.eldership(id) on delete cascade,
  friendly_name         text not null,
  address               text,
  responsible_member_id uuid,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz
);

create table if not exists public.priestship (
  id                    uuid primary key default gen_random_uuid(),
  church_id             uuid not null references public.church(id) on delete cascade,
  community_id          uuid not null references public.community(id) on delete cascade,
  friendly_name         text not null,
  responsible_member_id uuid,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz
);

-- The diagram listed HousePriestShipAddress twice; deduplicated to one column.
create table if not exists public.house_priestship (
  id                    uuid primary key default gen_random_uuid(),
  church_id             uuid not null references public.church(id) on delete cascade,
  priestship_id         uuid not null references public.priestship(id) on delete cascade,
  friendly_name         text not null,
  address               text,
  responsible_member_id uuid,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now(),
  deleted_at            timestamptz
);

create table if not exists public.member (
  id                  uuid primary key default gen_random_uuid(),
  church_id           uuid not null references public.church(id) on delete cascade,
  house_priestship_id uuid references public.house_priestship(id) on delete set null,
  name                text not null,
  surname             text not null,
  identity_number     text,
  gender              text,
  birth_date          date,
  contact_number      text,
  address             text,
  spiritual_gift_id   uuid references public.spiritual_gift_lookup(id) on delete set null,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  deleted_at          timestamptz
);

-- ===========================================================================
-- LOOKUPS (global, not tenant-scoped â€” readable by guests too, because the
-- language dropdown and voice selector must render before login)
-- ===========================================================================
create table if not exists public.language (
  id          uuid primary key default gen_random_uuid(),
  code        text not null unique,          -- BCP-47, e.g. 'en', 'af', 'zu'
  name        text not null,                 -- English name
  native_name text,                          -- endonym, shown in the dropdown
  sort_order  int not null default 100,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table if not exists public.songbook_type (
  id         uuid primary key default gen_random_uuid(),
  code       text not null unique,           -- hymnal | community_choir | event | special
  name       text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.voice_part (
  id         uuid primary key default gen_random_uuid(),
  code       text not null unique,           -- soprano | alto | tenor | bass | full | accompaniment
  name       text not null,
  sort_order int not null default 100,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.choir_type (
  id         uuid primary key default gen_random_uuid(),
  code       text not null unique,
  name       text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ===========================================================================
-- SONG DOMAIN
-- ===========================================================================

-- church_id NULL means a canonical song shared across all churches (the
-- standard hymnal repertoire). Only system_user may create those.
--
-- key_signature / tempo_bpm / time_signature are what make "every community
-- practises the same song at the same timing" enforceable.
create table if not exists public.song (
  id                   uuid primary key default gen_random_uuid(),
  church_id            uuid references public.church(id) on delete cascade,
  canonical_number     int,
  user_assigned_number text,
  title                text not null,
  genre                text,
  category             text,
  key_signature        text,
  tempo_bpm            int,
  time_signature       text,
  score_pdf_url        text,   -- scanned score incl. notation (Storage object path)
  score_notation       text,   -- optional machine-readable notation
  created_by           uuid references auth.users(id) on delete set null,
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  deleted_at           timestamptz
);

create index if not exists song_church_idx on public.song(church_id);
create index if not exists song_title_trgm_idx on public.song using gin (title gin_trgm_ops);
create index if not exists song_updated_at_idx on public.song(updated_at);

-- One row per line, as in the diagram, which keeps the door open for per-line
-- highlighting during synced practice later. stanza_number and is_refrain were
-- added because without them verses and choruses cannot be rendered correctly.
-- Column is line_text, not "text", to avoid colliding with the type name.
create table if not exists public.lyric_line (
  id            uuid primary key default gen_random_uuid(),
  song_id       uuid not null references public.song(id) on delete cascade,
  language_id   uuid not null references public.language(id) on delete cascade,
  stanza_number int not null default 1,
  line_number   int not null,
  line_text     text not null,
  is_refrain    boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,
  constraint lyric_line_unique_position
    unique (song_id, language_id, stanza_number, line_number)
);

create index if not exists lyric_line_song_lang_idx
  on public.lyric_line(song_id, language_id, stanza_number, line_number);

-- Replaces the diagram's Voice object, which had an MP3 URL but nothing saying
-- WHICH voice it was â€” required by "listen to the MP3 of a specific voice".
create table if not exists public.song_voice (
  id            uuid primary key default gen_random_uuid(),
  song_id       uuid not null references public.song(id) on delete cascade,
  voice_part_id uuid not null references public.voice_part(id) on delete cascade,
  mp3_url       text,          -- Storage object path; null = not recorded yet
  duration_ms   int,
  is_default    boolean not null default false,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,
  constraint song_voice_unique_part unique (song_id, voice_part_id)
);

create index if not exists song_voice_song_idx on public.song_voice(song_id);

-- ===========================================================================
-- SONGBOOKS
-- ===========================================================================
create table if not exists public.songbook (
  id                 uuid primary key default gen_random_uuid(),
  church_id          uuid not null references public.church(id) on delete cascade,
  songbook_type_id   uuid not null references public.songbook_type(id),
  owner_community_id uuid references public.community(id) on delete set null,
  friendly_name      text not null,
  description        text,
  cover_url          text,
  is_public          boolean not null default false, -- true => visible to guests
  is_default_hymnal  boolean not null default false, -- the guest landing book
  created_by         uuid references auth.users(id) on delete set null,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  deleted_at         timestamptz
);

-- At most one default hymnal per church.
create unique index if not exists songbook_one_default_hymnal_per_church
  on public.songbook(church_id)
  where is_default_hymnal and deleted_at is null;

create index if not exists songbook_church_idx on public.songbook(church_id);
create index if not exists songbook_owner_community_idx on public.songbook(owner_community_id);

-- THE KEY FIX vs the diagram: SongBookCollection had SongBookCollectionID as a
-- unique PK while holding a single SongID, which would have limited every
-- songbook to exactly one song. This is the real many-to-many.
--
-- number_in_book lives HERE, not on song, because the same song is #42 in the
-- hymnal and #7 in a choir book. This is what "type a number to find a song"
-- searches against.
create table if not exists public.songbook_song (
  songbook_id    uuid not null references public.songbook(id) on delete cascade,
  song_id        uuid not null references public.song(id) on delete cascade,
  number_in_book int,
  position       int,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  deleted_at     timestamptz,
  primary key (songbook_id, song_id)
);

create unique index if not exists songbook_song_number_unique
  on public.songbook_song(songbook_id, number_in_book)
  where number_in_book is not null and deleted_at is null;

create index if not exists songbook_song_book_number_idx
  on public.songbook_song(songbook_id, number_in_book);
create index if not exists songbook_song_song_idx
  on public.songbook_song(song_id);

-- Sharing a songbook outward. scope+target_id names the node it is shared
-- with; every community at or beneath that node gains read access.
create table if not exists public.songbook_share (
  id          uuid primary key default gen_random_uuid(),
  songbook_id uuid not null references public.songbook(id) on delete cascade,
  scope       share_scope not null,
  target_id   uuid not null,   -- polymorphic by scope; validated in app + trigger
  shared_by   uuid references auth.users(id) on delete set null,
  shared_at   timestamptz not null default now(),
  revoked_at  timestamptz,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create index if not exists songbook_share_target_idx
  on public.songbook_share(scope, target_id)
  where revoked_at is null;
create index if not exists songbook_share_songbook_idx
  on public.songbook_share(songbook_id);

-- Prevent the same songbook being shared twice to the same live target.
create unique index if not exists songbook_share_unique_live
  on public.songbook_share(songbook_id, scope, target_id)
  where revoked_at is null;

-- ===========================================================================
-- EVENTS
-- The diagram referenced Choir.EventID but never defined an Event table.
-- ===========================================================================
create table if not exists public.event (
  id              uuid primary key default gen_random_uuid(),
  church_id       uuid not null references public.church(id) on delete cascade,
  name            text not null,
  event_type      event_kind not null default 'standard',
  recurrence_rule text,      -- iCalendar RRULE for standard/recurring events
  starts_at       timestamptz,
  ends_at         timestamptz,
  location        text,
  created_by      uuid references auth.users(id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz
);

create index if not exists event_church_idx on public.event(church_id);
create index if not exists event_starts_at_idx on public.event(starts_at);

-- An event may carry several songbooks.
create table if not exists public.event_songbook (
  event_id    uuid not null references public.event(id) on delete cascade,
  songbook_id uuid not null references public.songbook(id) on delete cascade,
  position    int,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz,
  primary key (event_id, songbook_id)
);

-- ===========================================================================
-- CHOIRS
-- ===========================================================================
create table if not exists public.choir (
  id            uuid primary key default gen_random_uuid(),
  church_id     uuid not null references public.church(id) on delete cascade,
  choir_type_id uuid references public.choir_type(id) on delete set null,
  community_id  uuid references public.community(id) on delete cascade,
  event_id      uuid references public.event(id) on delete set null,
  songbook_id   uuid references public.songbook(id) on delete set null,
  friendly_name text,
  name          text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz
);

create index if not exists choir_church_idx on public.choir(church_id);
create index if not exists choir_community_idx on public.choir(community_id);

-- ===========================================================================
-- APP USERS / ROLES
-- Links Supabase auth.users to a church, a community and optionally a Member.
-- ===========================================================================
create table if not exists public.profile (
  id                    uuid primary key references auth.users(id) on delete cascade,
  church_id             uuid references public.church(id) on delete set null,
  community_id          uuid references public.community(id) on delete set null,
  member_id             uuid references public.member(id) on delete set null,
  role                  app_role not null default 'authenticated_user',
  display_name          text,
  preferred_language_id uuid references public.language(id) on delete set null,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create index if not exists profile_church_idx on public.profile(church_id);
create index if not exists profile_community_idx on public.profile(community_id);

-- ---------------------------------------------------------------------------
-- Deferred foreign keys (resolve the member <-> hierarchy circularity)
-- ---------------------------------------------------------------------------
do $$
declare
  t text;
begin
  foreach t in array array[
    'apostleship', 'overseership', 'eldership',
    'community', 'priestship', 'house_priestship'
  ]
  loop
    if not exists (
      select 1 from pg_constraint
      where conname = t || '_responsible_member_fk'
    ) then
      execute format(
        'alter table public.%I
           add constraint %I foreign key (responsible_member_id)
           references public.member(id) on delete set null',
        t, t || '_responsible_member_fk'
      );
    end if;
  end loop;
end $$;

-- ---------------------------------------------------------------------------
-- Attach the updated_at trigger to every table that has the column
-- ---------------------------------------------------------------------------
do $$
declare
  r record;
begin
  for r in
    select c.relname
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    join pg_attribute a on a.attrelid = c.oid
    where n.nspname = 'public'
      and c.relkind = 'r'
      and a.attname = 'updated_at'
      and not a.attisdropped
  loop
    execute format('drop trigger if exists trg_set_updated_at on public.%I', r.relname);
    execute format(
      'create trigger trg_set_updated_at before update on public.%I
         for each row execute function public.set_updated_at()',
      r.relname
    );
  end loop;
end $$;

-- <<<<<<<<<<<<<<<<<<<< END 01_schema.sql <<<<<<<<<<<<<<<<<<<<

-- >>>>>>>>>>>>>>>>>>>> BEGIN 02_functions.sql >>>>>>>>>>>>>>>>>>>>
-- ============================================================================
-- NOAH SongBook â€” 02_functions.sql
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
-- row being INSERTed is not in it. That made `insert ... returning` â€” which is
-- every PostgREST insert asking for the new row back â€” fail with "new row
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
-- filter, because this is the authorisation predicate for a book's CONTENTS â€”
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
-- never be placed in a songbook â€” the author cannot see the thing they must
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
-- of relation users". That is not fatal â€” AuthRepository.loadProfile() creates
-- the missing profile row from the client after sign-in â€” but an uncaught error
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
-- OPTIONAL LATER OPTIMISATION â€” do not enable yet.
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

-- <<<<<<<<<<<<<<<<<<<< END 02_functions.sql <<<<<<<<<<<<<<<<<<<<

-- >>>>>>>>>>>>>>>>>>>> BEGIN 03_policies.sql >>>>>>>>>>>>>>>>>>>>
-- ============================================================================
-- NOAH SongBook â€” 03_policies.sql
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
-- Guests are the Postgres `anon` role â€” there is no stored "guest" row.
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
  -- policies as a real user instead, impersonate a role â€” see the test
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
-- GLOBAL LOOKUPS â€” readable by everyone, including guests, because the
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
-- SONGBOOKS â€” the heart of the model. Guests reach the standard hymnal here.
-- ===========================================================================
-- The ROW form, not app_can_read_songbook(id): the id form re-queries this very
-- table and is STABLE, so it cannot see a row being inserted in the same
-- statement, which broke every `insert ... returning`.
--
-- Deliberately no `deleted_at is null` here. Soft delete exists so removals
-- replicate to offline clients (docs/DATA_MODEL.md Â§6), and a tombstone the
-- client cannot read is a tombstone that never arrives â€” the withdrawn book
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
-- SHARING â€” restricted to super_user / system_user, per the requirements.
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
-- EVENTS â€” creation restricted to super_user / system_user.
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
  -- service_role key â€” all already trusted with the whole database â€” and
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

-- <<<<<<<<<<<<<<<<<<<< END 03_policies.sql <<<<<<<<<<<<<<<<<<<<

-- >>>>>>>>>>>>>>>>>>>> BEGIN 04_seed.sql >>>>>>>>>>>>>>>>>>>>
-- ============================================================================
-- NOAH SongBook â€” 04_seed.sql
-- Idempotent: safe to run more than once (every insert is guarded).
--
-- WHAT IS REAL AND WHAT IS PLACEHOLDER
--   Real       : lookups (languages, voice parts, songbook/choir types),
--                hymn titles, keys, time signatures, tempos, numbering,
--                the org hierarchy, the sharing example, the events.
--   Placeholder: the LYRIC TEXT itself, and the media URLs.
--
-- Lyric text is deliberately structural ("Stanza 1, line 1 - ...") rather than
-- real hymn text. The authoritative words belong to your printed hymnals; a
-- half-remembered transcription in a book the congregation sings from would be
-- worse than an obvious placeholder. Load the real text with
-- tools/import_songs.dart, which replaces these rows in place.
--
-- Media URLs are Supabase Storage OBJECT PATHS for files that do not exist yet.
-- The app is built to show "score not available" / "no recording yet" rather
-- than error, so every screen still works before any media is uploaded.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Global lookups
-- ---------------------------------------------------------------------------
insert into public.language (code, name, native_name, sort_order) values
  ('en', 'English',   'English',    10),
  ('af', 'Afrikaans', 'Afrikaans',  20),
  ('zu', 'isiZulu',   'isiZulu',    30),
  ('st', 'Sesotho',   'Sesotho',    40),
  ('de', 'German',    'Deutsch',    50)
on conflict (code) do nothing;

insert into public.songbook_type (code, name) values
  ('hymnal',          'Hymnal'),
  ('community_choir', 'Community Choir Book'),
  ('event',           'Event Songbook'),
  ('special',         'Special Collection')
on conflict (code) do nothing;

insert into public.voice_part (code, name, sort_order) values
  ('full',          'Full Accompaniment', 10),
  ('soprano',       'Soprano',            20),
  ('alto',          'Alto',               30),
  ('tenor',         'Tenor',              40),
  ('bass',          'Bass',               50),
  ('accompaniment', 'Organ Only',         60)
on conflict (code) do nothing;

insert into public.choir_type (code, name) values
  ('mixed',   'Mixed Choir'),
  ('male',    'Male Choir'),
  ('female',  'Female Choir'),
  ('youth',   'Youth Choir'),
  ('children','Children''s Choir')
on conflict (code) do nothing;

insert into public.spiritual_gift_lookup (church_id, code, description, level) values
  (null, 'member',     'Member',       10),
  (null, 'sub_deacon', 'Sub-deacon',   20),
  (null, 'deacon',     'Deacon',       30),
  (null, 'priest',     'Priest',       40),
  (null, 'elder',      'Elder',        50),
  (null, 'overseer',   'Overseer',     60),
  (null, 'apostle',    'Apostle',      70)
on conflict do nothing;

-- ---------------------------------------------------------------------------
-- Demo tenant + hierarchy
-- Fixed UUIDs so this script is idempotent and the policy-test snippets in
-- 03_policies.sql can reference stable ids.
-- ---------------------------------------------------------------------------
insert into public.church (id, name, friendly_name, country) values
  ('11111111-1111-1111-1111-111111111111',
   'NOAH Church', 'NOAH', 'South Africa')
on conflict (id) do nothing;

insert into public.apostleship (id, church_id, friendly_name, country) values
  ('22222222-2222-2222-2222-222222222222',
   '11111111-1111-1111-1111-111111111111',
   'Southern Africa Apostleship', 'South Africa')
on conflict (id) do nothing;

insert into public.overseership (id, church_id, apostleship_id, friendly_name, country, province) values
  ('33333333-3333-3333-3333-333333333333',
   '11111111-1111-1111-1111-111111111111',
   '22222222-2222-2222-2222-222222222222',
   'Gauteng Overseership', 'South Africa', 'Gauteng')
on conflict (id) do nothing;

insert into public.eldership (id, church_id, overseership_id, friendly_name, country, province) values
  ('44444444-4444-4444-4444-444444444444',
   '11111111-1111-1111-1111-111111111111',
   '33333333-3333-3333-3333-333333333333',
   'Pretoria Eldership', 'South Africa', 'Gauteng')
on conflict (id) do nothing;

-- Two communities under the SAME eldership. This is what makes the sharing
-- demo meaningful: a book owned by Bethlehem, shared at eldership scope, must
-- become visible to Sharon without being copied.
insert into public.community (id, church_id, eldership_id, friendly_name, address) values
  ('55555555-5555-5555-5555-555555555551',
   '11111111-1111-1111-1111-111111111111',
   '44444444-4444-4444-4444-444444444444',
   'Bethlehem Community', '12 Church Street, Pretoria'),
  ('55555555-5555-5555-5555-555555555552',
   '11111111-1111-1111-1111-111111111111',
   '44444444-4444-4444-4444-444444444444',
   'Sharon Community', '48 Hope Avenue, Centurion')
on conflict (id) do nothing;

insert into public.priestship (id, church_id, community_id, friendly_name) values
  ('66666666-6666-6666-6666-666666666661',
   '11111111-1111-1111-1111-111111111111',
   '55555555-5555-5555-5555-555555555551',
   'Bethlehem Priestship')
on conflict (id) do nothing;

insert into public.house_priestship (id, church_id, priestship_id, friendly_name, address) values
  ('77777777-7777-7777-7777-777777777771',
   '11111111-1111-1111-1111-111111111111',
   '66666666-6666-6666-6666-666666666661',
   'Bethlehem House Priestship', '12 Church Street, Pretoria')
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- Songs
-- Canonical repertoire: church_id is NULL, meaning shared across all churches.
-- Titles/keys/tempos are real; see the header note about lyric text.
-- ---------------------------------------------------------------------------
insert into public.song
  (id, church_id, canonical_number, title, genre, category,
   key_signature, tempo_bpm, time_signature, score_pdf_url)
values
  ('a0000000-0000-0000-0000-000000000001', null, 1,  'Amazing Grace',                    'Hymn', 'Grace',       'G',  72, '3/4', 'scores/amazing-grace.pdf'),
  ('a0000000-0000-0000-0000-000000000002', null, 2,  'Abide With Me',                    'Hymn', 'Evening',     'Eb', 64, '4/4', 'scores/abide-with-me.pdf'),
  ('a0000000-0000-0000-0000-000000000003', null, 3,  'Holy, Holy, Holy',                 'Hymn', 'Worship',     'D',  88, '4/4', 'scores/holy-holy-holy.pdf'),
  ('a0000000-0000-0000-0000-000000000004', null, 4,  'Rock of Ages',                     'Hymn', 'Redemption',  'Ab', 76, '4/4', 'scores/rock-of-ages.pdf'),
  ('a0000000-0000-0000-0000-000000000005', null, 5,  'Nearer, My God, to Thee',          'Hymn', 'Comfort',     'F',  69, '4/4', 'scores/nearer-my-god.pdf'),
  ('a0000000-0000-0000-0000-000000000006', null, 6,  'What a Friend We Have in Jesus',   'Hymn', 'Prayer',      'F',  80, '4/4', 'scores/what-a-friend.pdf'),
  ('a0000000-0000-0000-0000-000000000007', null, 7,  'Blessed Assurance',                'Hymn', 'Assurance',   'D',  92, '9/8', 'scores/blessed-assurance.pdf'),
  ('a0000000-0000-0000-0000-000000000008', null, 8,  'Be Thou My Vision',                'Hymn', 'Devotion',    'Eb', 84, '3/4', 'scores/be-thou-my-vision.pdf'),
  ('a0000000-0000-0000-0000-000000000009', null, 9,  'Praise God, From Whom All Blessings Flow', 'Hymn', 'Doxology', 'G', 96, '4/4', 'scores/doxology.pdf'),
  ('a0000000-0000-0000-0000-000000000010', null, 10, 'Silent Night',                     'Hymn', 'Christmas',   'Bb', 60, '6/8', 'scores/silent-night.pdf')
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- Lyrics â€” PLACEHOLDER TEXT, real STRUCTURE.
-- Two stanzas plus a refrain, in English / Afrikaans / isiZulu, generated for
-- every song. This exercises the language dropdown, stanza grouping, refrain
-- styling and line ordering without inventing hymn text.
--
-- Note song 10 gets English only, on purpose: the UI must degrade gracefully
-- when a language has no lyrics for a song, and this is the fixture for that.
-- ---------------------------------------------------------------------------
insert into public.lyric_line
  (song_id, language_id, stanza_number, line_number, line_text, is_refrain)
select
  s.id,
  l.id,
  v.stanza,
  v.line,
  case
    when v.stanza = 0
      then format('[%s] Refrain, line %s of "%s" - replace via importer',
                  upper(l.code), v.line, s.title)
    else format('[%s] Stanza %s, line %s of "%s" - replace via importer',
                upper(l.code), v.stanza, v.line, s.title)
  end,
  v.stanza = 0
from public.song s
cross join public.language l
cross join (values
    (0, 1), (0, 2),          -- refrain
    (1, 1), (1, 2), (1, 3), (1, 4),
    (2, 1), (2, 2), (2, 3), (2, 4)
  ) as v(stanza, line)
where s.church_id is null
  and l.code in ('en', 'af', 'zu')
  -- deliberate gap: song 10 is English-only, to test the "no lyrics in this
  -- language" path in the UI
  and not (s.canonical_number = 10 and l.code <> 'en')
on conflict (song_id, language_id, stanza_number, line_number) do nothing;

-- ---------------------------------------------------------------------------
-- Recordings â€” one row per available voice part.
-- mp3_url is a Storage path that does not exist yet; the app renders these as
-- "no recording yet" until the importer uploads audio.
-- 'full' is marked is_default: that is what plays for a community with no
-- organist connecting a phone to the PA system.
-- ---------------------------------------------------------------------------
insert into public.song_voice (song_id, voice_part_id, mp3_url, is_default)
select
  s.id,
  vp.id,
  format('audio/%s/%s.mp3',
         regexp_replace(lower(s.title), '[^a-z0-9]+', '-', 'g'),
         vp.code),
  vp.code = 'full'
from public.song s
cross join public.voice_part vp
where s.church_id is null
  -- Songs 1-3 get the full four-part breakdown so the voice selector has
  -- something real to switch between; the rest get full accompaniment only.
  and (
    vp.code = 'full'
    or (s.canonical_number <= 3 and vp.code in ('soprano', 'alto', 'tenor', 'bass'))
  )
on conflict (song_id, voice_part_id) do nothing;

-- ---------------------------------------------------------------------------
-- Songbooks
-- ---------------------------------------------------------------------------
-- 1. The standard hymnal: is_public => guests can read it, is_default_hymnal
--    => it is the guest landing page.
insert into public.songbook
  (id, church_id, songbook_type_id, owner_community_id,
   friendly_name, description, is_public, is_default_hymnal)
select
  'b0000000-0000-0000-0000-00000000000a',
  '11111111-1111-1111-1111-111111111111',
  st.id,
  null,
  'NOAH Standard Hymnal',
  'The standard hymnal, available to everyone without signing in.',
  true,
  true
from public.songbook_type st where st.code = 'hymnal'
on conflict (id) do nothing;

-- 2. A community choir book owned by Bethlehem and NOT public.
insert into public.songbook
  (id, church_id, songbook_type_id, owner_community_id,
   friendly_name, description, is_public, is_default_hymnal)
select
  'b0000000-0000-0000-0000-00000000000b',
  '11111111-1111-1111-1111-111111111111',
  st.id,
  '55555555-5555-5555-5555-555555555551',
  'Bethlehem Choir Book',
  'Bethlehem Community choir repertoire. Shared with Pretoria Eldership.',
  false,
  false
from public.songbook_type st where st.code = 'community_choir'
on conflict (id) do nothing;

-- 3. A private book owned by Sharon, shared with nobody. This is the negative
--    control: a Bethlehem member must NOT see this one.
insert into public.songbook
  (id, church_id, songbook_type_id, owner_community_id,
   friendly_name, description, is_public, is_default_hymnal)
select
  'b0000000-0000-0000-0000-00000000000c',
  '11111111-1111-1111-1111-111111111111',
  st.id,
  '55555555-5555-5555-5555-555555555552',
  'Sharon Choir Book (private)',
  'Not shared - used to verify that unshared books stay invisible.',
  false,
  false
from public.songbook_type st where st.code = 'community_choir'
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- Songbook contents.
-- NOTE the numbering: Amazing Grace is #1 in the hymnal but #7 in the choir
-- book. That is precisely why number_in_book lives on this join table and not
-- on song, and it is the fixture for the "search by number" feature.
-- ---------------------------------------------------------------------------
insert into public.songbook_song (songbook_id, song_id, number_in_book, position)
select
  'b0000000-0000-0000-0000-00000000000a',
  s.id,
  s.canonical_number,
  s.canonical_number
from public.song s
where s.church_id is null
on conflict (songbook_id, song_id) do nothing;

insert into public.songbook_song (songbook_id, song_id, number_in_book, position)
values
  ('b0000000-0000-0000-0000-00000000000b', 'a0000000-0000-0000-0000-000000000001', 7, 1),
  ('b0000000-0000-0000-0000-00000000000b', 'a0000000-0000-0000-0000-000000000003', 8, 2),
  ('b0000000-0000-0000-0000-00000000000b', 'a0000000-0000-0000-0000-000000000007', 9, 3)
on conflict (songbook_id, song_id) do nothing;

insert into public.songbook_song (songbook_id, song_id, number_in_book, position)
values
  ('b0000000-0000-0000-0000-00000000000c', 'a0000000-0000-0000-0000-000000000010', 1, 1)
on conflict (songbook_id, song_id) do nothing;

-- ---------------------------------------------------------------------------
-- The sharing example: Bethlehem's book shared at ELDERSHIP scope, so every
-- community under Pretoria Eldership (including Sharon) gains read access.
-- ---------------------------------------------------------------------------
insert into public.songbook_share (songbook_id, scope, target_id)
values
  ('b0000000-0000-0000-0000-00000000000b',
   'eldership',
   '44444444-4444-4444-4444-444444444444')
on conflict do nothing;

-- ---------------------------------------------------------------------------
-- Events: one recurring standard event, one ad-hoc special event.
-- ---------------------------------------------------------------------------
insert into public.event
  (id, church_id, name, event_type, recurrence_rule, starts_at, location)
values
  ('c0000000-0000-0000-0000-00000000000a',
   '11111111-1111-1111-1111-111111111111',
   'Sunday Divine Service',
   'standard',
   'FREQ=WEEKLY;BYDAY=SU;BYHOUR=9',
   null,
   'All communities'),
  ('c0000000-0000-0000-0000-00000000000b',
   '11111111-1111-1111-1111-111111111111',
   'Apostle Service - Pretoria Eldership',
   'special',
   null,
   now() + interval '30 days',
   'Pretoria City Hall')
on conflict (id) do nothing;

-- The special event draws on both the standard hymnal and the choir book,
-- demonstrating that one event can carry several songbooks.
insert into public.event_songbook (event_id, songbook_id, position)
values
  ('c0000000-0000-0000-0000-00000000000a', 'b0000000-0000-0000-0000-00000000000a', 1),
  ('c0000000-0000-0000-0000-00000000000b', 'b0000000-0000-0000-0000-00000000000a', 1),
  ('c0000000-0000-0000-0000-00000000000b', 'b0000000-0000-0000-0000-00000000000b', 2)
on conflict (event_id, songbook_id) do nothing;

-- ---------------------------------------------------------------------------
-- A choir, linked to the special event and to Bethlehem's book.
-- ---------------------------------------------------------------------------
insert into public.choir
  (id, church_id, choir_type_id, community_id, event_id, songbook_id,
   friendly_name, name)
select
  'd0000000-0000-0000-0000-00000000000a',
  '11111111-1111-1111-1111-111111111111',
  ct.id,
  '55555555-5555-5555-5555-555555555551',
  'c0000000-0000-0000-0000-00000000000b',
  'b0000000-0000-0000-0000-00000000000b',
  'Bethlehem Mixed Choir',
  'Bethlehem Mixed Choir'
from public.choir_type ct where ct.code = 'mixed'
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- Test users.
--
-- Profiles cannot be seeded here: profile.id references auth.users(id), so the
-- accounts have to exist first. That, and the role assignment, now live in
-- **06_test_users.sql** â€” run it after this script.
--
-- Two things forced them into their own file rather than a commented block:
-- Supabase's Auth API refuses @example.com addresses, so the accounts cannot be
-- created by signing up; and the app_guard_profile_update trigger refused the
-- assignment itself, because auth.uid() is null in the SQL editor and the first
-- system_user therefore had nobody privileged enough to create it.
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- Sanity checks
-- ---------------------------------------------------------------------------
do $$
declare
  v_songs     int;
  v_lyrics    int;
  v_hymnal    int;
  v_ag_hymnal int;
  v_ag_choir  int;
begin
  select count(*) into v_songs  from public.song where church_id is null;
  select count(*) into v_lyrics from public.lyric_line;
  select count(*) into v_hymnal from public.songbook_song
    where songbook_id = 'b0000000-0000-0000-0000-00000000000a';

  select number_in_book into v_ag_hymnal from public.songbook_song
    where songbook_id = 'b0000000-0000-0000-0000-00000000000a'
      and song_id = 'a0000000-0000-0000-0000-000000000001';
  select number_in_book into v_ag_choir from public.songbook_song
    where songbook_id = 'b0000000-0000-0000-0000-00000000000b'
      and song_id = 'a0000000-0000-0000-0000-000000000001';

  raise notice 'seed: % canonical songs, % lyric lines, % songs in the hymnal',
    v_songs, v_lyrics, v_hymnal;
  raise notice 'seed: Amazing Grace is #% in the hymnal and #% in the choir book',
    v_ag_hymnal, v_ag_choir;

  assert v_songs = 10,      'expected 10 canonical songs';
  assert v_hymnal = 10,     'expected 10 songs in the standard hymnal';
  assert v_ag_hymnal = 1,   'expected Amazing Grace to be #1 in the hymnal';
  assert v_ag_choir = 7,    'expected Amazing Grace to be #7 in the choir book';
end $$;

-- <<<<<<<<<<<<<<<<<<<< END 04_seed.sql <<<<<<<<<<<<<<<<<<<<

-- >>>>>>>>>>>>>>>>>>>> BEGIN 05_storage.sql >>>>>>>>>>>>>>>>>>>>
-- ============================================================================
-- NOAH SongBook â€” 05_storage.sql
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
create policy song_media_read on storage.objects
  for select to anon, authenticated
  using (
    bucket_id = 'song-media'
    and (
      exists (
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
-- object, so the read predicate cannot be reused here â€” there would be nothing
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

-- <<<<<<<<<<<<<<<<<<<< END 05_storage.sql <<<<<<<<<<<<<<<<<<<<


