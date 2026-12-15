-- ============================================================
-- Phintech Phase 9 — My Profile self-edit (2026-12-15)
-- Run ONCE in the Supabase SQL Editor ("Run without RLS").
--
-- The My Profile screen lets a signed-in user fill in their own
-- missing information. Profiles and teachers already allow
-- "update own" (phase1); students did not (admin-only), so a
-- student could not save father name / guardian phone / etc.
-- This adds student self-update, plus guard triggers so nobody
-- can use self-edit to change admin-controlled fields:
--   student: class, roll number, admission number/date
--   teacher: subject, joining date
-- (Role changes are already blocked by phase1d.)
-- Safe to re-run.
-- ============================================================

drop policy if exists "students: update own or admin" on public.students;
create policy "students: update own or admin"
  on public.students for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

create or replace function public.protect_student_admin_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    if new.class_id is distinct from old.class_id
       or new.roll_number is distinct from old.roll_number
       or new.admission_no is distinct from old.admission_no
       or new.admission_date is distinct from old.admission_date
       or new.profile_id is distinct from old.profile_id then
      raise exception 'Only an admin can change class, roll or admission details';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists protect_student_admin_fields on public.students;
create trigger protect_student_admin_fields
  before update on public.students
  for each row execute function public.protect_student_admin_fields();

create or replace function public.protect_teacher_admin_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    if new.subject is distinct from old.subject
       or new.joining_date is distinct from old.joining_date
       or new.profile_id is distinct from old.profile_id then
      raise exception 'Only an admin can change subject or joining date';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists protect_teacher_admin_fields on public.teachers;
create trigger protect_teacher_admin_fields
  before update on public.teachers
  for each row execute function public.protect_teacher_admin_fields();
