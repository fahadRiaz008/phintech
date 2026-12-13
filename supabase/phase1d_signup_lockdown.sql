-- ============================================================
-- Phintech Phase 1d — Signup lockdown (2026-12-13)
-- Run this ONCE in the Supabase SQL Editor, AFTER redeploying
-- the updated create-user Edge Function (it now stamps
-- app_metadata.created_by_admin on accounts the Admin creates).
--
-- Why: the old handle_new_user trigger trusted the "role" sent
-- at signup, so anyone could sign up as Admin — from the app or
-- straight through the API. Also, the profiles update policy
-- let a user edit their own row, including changing their own
-- role to admin. Both holes are closed here:
--
--   1. A role from signup metadata is honoured ONLY when the
--      account was created by the Admin panel (the Edge Function
--      sets app_metadata.created_by_admin, which a public signup
--      cannot set). Everyone else becomes a plain student.
--   2. Nobody except an existing Admin (or the service role)
--      can change a profile's role.
-- ============================================================

-- 1. Signup trigger: never trust a public signup's role.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.email,
    case
      when new.raw_app_meta_data ->> 'created_by_admin' = 'true'
       and new.raw_user_meta_data ->> 'role' in ('admin', 'teacher', 'student')
        then new.raw_user_meta_data ->> 'role'
      else 'student'
    end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 2. Role protection: only an Admin (or the service role, where
--    auth.uid() is null) may change a profile's role. A student
--    or teacher editing their own profile keeps their role.
create or replace function public.protect_profile_role()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.role is distinct from old.role
     and auth.uid() is not null
     and not public.is_admin() then
    raise exception 'Only an admin can change a user role';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_profile_role on public.profiles;
create trigger protect_profile_role
  before update on public.profiles
  for each row execute function public.protect_profile_role();
