-- ============================================================
-- Phintech LMS — Phase 1: Core schema
-- Tables: profiles, classes, teachers, students, teacher_classes
-- Plan: docs/supabase_schema_plan.md
--
-- HOW TO RUN: Supabase Dashboard -> SQL Editor -> paste this
-- whole file -> Run. It is safe to run more than once.
--
-- Structure: ALL tables are created first, then functions,
-- then RLS policies — so nothing references a table or column
-- that does not exist yet.
-- ============================================================

create extension if not exists pgcrypto;

-- ============================================================
-- PART 1 — Tables
-- ============================================================

-- 1. profiles — one row per login user
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  email text not null unique,
  role text not null check (role in ('admin', 'teacher', 'student')),
  created_at timestamptz not null default now()
);

create index if not exists profiles_role_idx on public.profiles (role);

-- 2. classes
create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  created_at timestamptz not null default now()
);

-- 3. teachers — extra info for role = teacher
create table if not exists public.teachers (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  subject text not null default '',
  created_at timestamptz not null default now()
);

-- 4. students — extra info for role = student
create table if not exists public.students (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  class_id uuid references public.classes (id) on delete set null,
  roll_number text not null default '',
  admission_no text unique,
  admission_date date not null default current_date,
  created_at timestamptz not null default now()
);

create index if not exists students_class_idx on public.students (class_id);

-- 5. teacher_classes — Admin's assignments
--    (teacher panel shows only these classes for that teacher)
create table if not exists public.teacher_classes (
  teacher_id uuid not null references public.profiles (id) on delete cascade,
  class_id uuid not null references public.classes (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (teacher_id, class_id)
);

create index if not exists teacher_classes_class_idx
  on public.teacher_classes (class_id);

-- ============================================================
-- PART 2 — Helper functions
-- (security definer, so RLS policies can read the caller's
-- own role without recursive policy checks)
-- ============================================================

create or replace function public.my_role()
returns text
language sql
security definer
set search_path = public
stable
as $$
  select role from public.profiles where id = auth.uid()
$$;

create or replace function public.is_admin()
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select coalesce(public.my_role() = 'admin', false)
$$;

-- Auto-create a profile when a user signs up.
-- The app passes full_name and role in the signup metadata
-- (supabase.auth.signUp(..., data: {'full_name': ..., 'role': ...})).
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
      -- Role is honoured only for accounts the Admin created
      -- (create-user Edge Function stamps app_metadata); a public
      -- signup can never make itself admin/teacher.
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

-- ============================================================
-- PART 3 — Row Level Security + policies
-- ============================================================

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.teachers enable row level security;
alter table public.students enable row level security;
alter table public.teacher_classes enable row level security;

-- profiles ---------------------------------------------------
drop policy if exists "profiles: read own or admin" on public.profiles;
create policy "profiles: read own or admin"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles: update own or admin" on public.profiles;
create policy "profiles: update own or admin"
  on public.profiles for update
  to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

drop policy if exists "profiles: admin insert" on public.profiles;
create policy "profiles: admin insert"
  on public.profiles for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "profiles: admin delete" on public.profiles;
create policy "profiles: admin delete"
  on public.profiles for delete
  to authenticated
  using (public.is_admin());

-- classes ----------------------------------------------------
drop policy if exists "classes: read all" on public.classes;
create policy "classes: read all"
  on public.classes for select
  to authenticated
  using (true);

drop policy if exists "classes: admin write" on public.classes;
create policy "classes: admin write"
  on public.classes for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- teachers ---------------------------------------------------
drop policy if exists "teachers: read all" on public.teachers;
create policy "teachers: read all"
  on public.teachers for select
  to authenticated
  using (true);

drop policy if exists "teachers: admin write" on public.teachers;
create policy "teachers: admin write"
  on public.teachers for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "teachers: update own or admin" on public.teachers;
create policy "teachers: update own or admin"
  on public.teachers for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

drop policy if exists "teachers: admin delete" on public.teachers;
create policy "teachers: admin delete"
  on public.teachers for delete
  to authenticated
  using (public.is_admin());

-- students ---------------------------------------------------
drop policy if exists "students: read own, teacher of class, or admin" on public.students;
create policy "students: read own, teacher of class, or admin"
  on public.students for select
  to authenticated
  using (
    profile_id = auth.uid()
    or public.is_admin()
    or exists (
      select 1 from public.teacher_classes tc
      where tc.teacher_id = auth.uid()
        and tc.class_id = students.class_id
    )
  );

drop policy if exists "students: admin write" on public.students;
create policy "students: admin write"
  on public.students for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- teacher_classes ---------------------------------------------
drop policy if exists "teacher_classes: read own or admin" on public.teacher_classes;
create policy "teacher_classes: read own or admin"
  on public.teacher_classes for select
  to authenticated
  using (teacher_id = auth.uid() or public.is_admin());

drop policy if exists "teacher_classes: admin write" on public.teacher_classes;
create policy "teacher_classes: admin write"
  on public.teacher_classes for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ============================================================
-- PART 4 — Seed data + grants
-- ============================================================

-- Seed the 12 classes already used in the app UI.
insert into public.classes (name) values
  ('Nursery'), ('Prep'),
  ('Class 1'), ('Class 2'), ('Class 3'), ('Class 4'), ('Class 5'),
  ('Class 6'), ('Class 7'), ('Class 8'), ('Class 9'), ('Class 10')
on conflict (name) do nothing;

-- Grants (RLS still applies on top of these)
grant select, insert, update, delete
  on public.profiles, public.classes, public.teachers,
     public.students, public.teacher_classes
  to authenticated;

grant execute on function public.my_role() to authenticated;
grant execute on function public.is_admin() to authenticated;

-- ============================================================
-- After running this:
-- 1. Sign up once in the app choosing role "admin" (or update
--    your profiles row's role to 'admin' in the Table Editor)
--    so you have an admin account.
-- 2. The app (Auth + Admin) is already wired to these tables.
-- ============================================================
