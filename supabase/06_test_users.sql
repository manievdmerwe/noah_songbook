-- ============================================================================
-- NOAH SongBook — 06_test_users.sql
-- Creates the four test accounts and assigns their church, community and role.
-- Run AFTER all_in_one.sql, in the Supabase SQL Editor. Re-runnable.
--
-- WHY THIS FILE EXISTS INSTEAD OF "add the users in the Dashboard":
--
-- 1. Supabase's Auth API rejects @example.com with `email_address_invalid`, so
--    these accounts cannot be created through sign-up at all.
-- 2. Inserting into auth.users directly sends no email and needs no Auth
--    configuration — `email_confirmed_at` is set here, so it does not matter
--    whether "Confirm email" is on or off. Turn it back on afterwards if you
--    switched it off.
-- 3. The role assignment could not run at all before the guard fix below.
--
-- These are throwaway development accounts. Do not create real users this way:
-- go through the app's registration screen, which is what real sign-up uses.
-- ============================================================================

set search_path = public, extensions;

-- ---------------------------------------------------------------------------
-- Corrections to 02/03, applied here so this file alone finishes the setup.
-- Both are already in the numbered scripts; re-running them is harmless.
-- ---------------------------------------------------------------------------

-- (a) The privilege-escalation guard rejected ANY change to role/church_id/
--     community_id/member_id unless the caller was already a system_user. In
--     the SQL editor auth.uid() is null, so app_is_system() is false and the
--     assignment block below was refused — the first system_user could never be
--     created. A session with no JWT is the SQL editor, psql or service_role,
--     all of which already hold full database access; `anon` never reaches this
--     trigger because it has no UPDATE privilege on profile.
create or replace function public.app_guard_profile_update()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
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

-- (b) PostgreSQL grants EXECUTE to PUBLIC on every new function, so revoking
--     the access-token hook from anon and authenticated alone left it callable
--     by anyone holding the anon key — and it returns any user's role, church
--     and community given their uuid.
revoke execute on function public.custom_access_token_hook(jsonb)
  from public, anon, authenticated;

do $$
begin
  if exists (select 1 from pg_roles where rolname = 'supabase_auth_admin') then
    grant execute on function public.custom_access_token_hook(jsonb)
      to supabase_auth_admin;
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- The accounts. All four share one password: NoahTest#2026
-- ---------------------------------------------------------------------------
do $$
declare
  v_password constant text := 'NoahTest#2026';
  u record;
begin
  for u in
    select *
    from (values
      ('member@example.com', 'Bethlehem Member'),
      ('sharon@example.com', 'Sharon Member'),
      ('super@example.com',  'NOAH Super User'),
      ('admin@example.com',  'System Administrator')
    ) as t(email, display_name)
  loop
    if exists (select 1 from auth.users where email = u.email) then
      continue;
    end if;

    insert into auth.users (
      instance_id, id, aud, role, email, encrypted_password,
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at,
      -- GoTrue expects empty strings rather than nulls in the token columns.
      confirmation_token, recovery_token, email_change_token_new, email_change
    ) values (
      '00000000-0000-0000-0000-000000000000',
      gen_random_uuid(), 'authenticated', 'authenticated', u.email,
      crypt(v_password, gen_salt('bf')),
      now(),
      jsonb_build_object('provider', 'email', 'providers', array['email']),
      jsonb_build_object('display_name', u.display_name),
      now(), now(),
      '', '', '', ''
    );
  end loop;
end $$;

-- Profile rows. The auth.users trigger creates these when it was allowed to
-- exist; this covers the case where it was not, and is a no-op otherwise.
insert into public.profile (id, display_name)
select u.id, coalesce(u.raw_user_meta_data ->> 'display_name', u.email)
from auth.users u
where u.email in ('member@example.com', 'sharon@example.com',
                  'super@example.com', 'admin@example.com')
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- Assignments. This is the block that used to be commented out in 04_seed.sql.
-- ---------------------------------------------------------------------------

-- Ordinary member of Bethlehem
update public.profile set
  church_id    = '11111111-1111-1111-1111-111111111111',
  community_id = '55555555-5555-5555-5555-555555555551',
  role         = 'authenticated_user',
  display_name = 'Bethlehem Member'
where id = (select id from auth.users where email = 'member@example.com');

-- Ordinary member of Sharon. The negative control: Sharon must not see
-- Bethlehem's private book except through the eldership-scoped share that
-- 04_seed.sql creates — so they SHOULD see it, and must NOT see anything that
-- was never shared.
update public.profile set
  church_id    = '11111111-1111-1111-1111-111111111111',
  community_id = '55555555-5555-5555-5555-555555555552',
  role         = 'authenticated_user',
  display_name = 'Sharon Member'
where id = (select id from auth.users where email = 'sharon@example.com');

-- Super user: everything inside NOAH church; may share and create events
update public.profile set
  church_id    = '11111111-1111-1111-1111-111111111111',
  community_id = '55555555-5555-5555-5555-555555555551',
  role         = 'super_user',
  display_name = 'NOAH Super User'
where id = (select id from auth.users where email = 'super@example.com');

-- System administrator: everything, every church
update public.profile set
  role         = 'system_user',
  display_name = 'System Administrator'
where id = (select id from auth.users where email = 'admin@example.com');

-- ---------------------------------------------------------------------------
-- What you should see
-- ---------------------------------------------------------------------------
select p.display_name, u.email, p.role, p.community_id
from public.profile p
join auth.users u on u.id = p.id
order by p.role, u.email;

do $$
declare
  v_users int;
  v_assigned int;
begin
  select count(*) into v_users from auth.users
   where email in ('member@example.com', 'sharon@example.com',
                   'super@example.com', 'admin@example.com');
  select count(*) into v_assigned from public.profile
   where role = 'system_user' or community_id is not null;

  assert v_users = 4,    format('expected 4 test users, found %s', v_users);
  assert v_assigned >= 4, format('expected 4 assigned profiles, found %s', v_assigned);
  raise notice 'test users ready: 4 accounts, password NoahTest#2026';
end $$;
