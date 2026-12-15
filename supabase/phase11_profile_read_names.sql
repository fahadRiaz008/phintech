-- ============================================================
-- Phintech Phase 11 — Let teachers/students read each other's
-- names + photos (2026-12-15)
-- Run ONCE in the Supabase SQL Editor ("Run without RLS" —
-- the policies are defined inside this file). Safe to re-run.
--
-- WHY: phase1's only profiles SELECT policy is
-- "profiles: read own or admin". So when a teacher opens
-- Classes, the join profiles(full_name, avatar_url) on their
-- students returns null for every student -> blank names and
-- '?' avatars. Same for a student/teacher reading a teacher's
-- name (timetable). This adds three narrow SELECT policies,
-- keeping the existing own/admin policy untouched:
--   (a) a teacher can read the profiles of students in the
--       classes assigned to them;
--   (b) a student can read the profiles of teachers assigned
--       to their own class;
--   (c) a teacher can read other teachers' profiles (so
--       timetable teacher names show).
--
-- NOTE on email: RLS is row-level, so these policies expose
-- the same existing profiles columns (no new columns are
-- added); the app only ever selects full_name / avatar_url
-- for other people. Nobody gains access to profiles outside
-- the three scopes above.
--
-- The checks live in security-definer helper functions so the
-- policies never query profiles/students/teacher_classes
-- under RLS themselves (that would recurse).
-- ============================================================

-- (a) Is [target] a student in a class assigned to me?
create or replace function public.teacher_can_read_student_profile(target uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1
    from public.students s
    join public.teacher_classes tc on tc.class_id = s.class_id
    where s.profile_id = target
      and tc.teacher_id = auth.uid()
  )
$$;

-- (b) Is [target] a teacher assigned to my (student) class?
create or replace function public.student_can_read_teacher_profile(target uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1
    from public.students s
    join public.teacher_classes tc on tc.class_id = s.class_id
    where s.profile_id = auth.uid()
      and tc.teacher_id = target
  )
$$;

-- (c) Am I a teacher, and is [target] a teacher too?
create or replace function public.teacher_can_read_teacher_profile(target uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select coalesce(public.my_role() = 'teacher', false)
     and exists (
       select 1 from public.teachers t where t.profile_id = target
     )
$$;

alter table public.profiles enable row level security;

drop policy if exists "profiles: teacher reads own class students" on public.profiles;
create policy "profiles: teacher reads own class students"
  on public.profiles for select
  to authenticated
  using (public.teacher_can_read_student_profile(id));

drop policy if exists "profiles: student reads own class teachers" on public.profiles;
create policy "profiles: student reads own class teachers"
  on public.profiles for select
  to authenticated
  using (public.student_can_read_teacher_profile(id));

drop policy if exists "profiles: teacher reads other teachers" on public.profiles;
create policy "profiles: teacher reads other teachers"
  on public.profiles for select
  to authenticated
  using (public.teacher_can_read_teacher_profile(id));

grant execute on function public.teacher_can_read_student_profile(uuid) to authenticated;
grant execute on function public.student_can_read_teacher_profile(uuid) to authenticated;
grant execute on function public.teacher_can_read_teacher_profile(uuid) to authenticated;
