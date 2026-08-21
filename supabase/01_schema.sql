-- ============================================================================
-- NOAH SongBook — 01_schema.sql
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
-- LOOKUPS (global, not tenant-scoped — readable by guests too, because the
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
-- WHICH voice it was — required by "listen to the MP3 of a specific voice".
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
