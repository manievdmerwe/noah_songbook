-- ============================================================================
-- NOAH SongBook — 04_seed.sql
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
-- Lyrics — PLACEHOLDER TEXT, real STRUCTURE.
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
-- Recordings — one row per available voice part.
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
-- **06_test_users.sql** — run it after this script.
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
