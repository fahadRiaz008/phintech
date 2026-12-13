-- ============================================================
-- Phintech LMS — Phase 4: Test results
-- Table: test_results
--
-- RUN THIS AFTER Phase 2 (supabase/phase2_teaching.sql), same way:
-- Supabase Dashboard -> SQL Editor -> paste -> Run.
-- It is safe to run more than once.
--
-- What it unlocks: teachers enter test marks for their assigned
-- classes and publish them; a student sees only their own
-- PUBLISHED results in the student portal. Draft (unpublished)
-- results stay visible to the teacher and the Admin only.
-- ============================================================

-- ------------------------------------------------------------
-- 13. test_results — teacher of the class writes, student reads
--     own published rows, admin reads/writes everything
-- ------------------------------------------------------------
create table if not exists public.test_results (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles (id) on delete cascade,
  class_id uuid not null references public.classes (id) on delete cascade,
  subject text not null,
  test_name text not null,
  total_marks int not null check (total_marks > 0),
  obtained_marks int not null default 0 check (obtained_marks >= 0),
  test_date date not null,
  published boolean not null default false,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  unique (student_id, subject, test_name, test_date)
);

create index if not exists test_results_student_idx
  on public.test_results (student_id, test_date);

create index if not exists test_results_class_idx
  on public.test_results (class_id, test_date);

alter table public.test_results enable row level security;

drop policy if exists "test_results: read admin, teacher of class, or own published" on public.test_results;
create policy "test_results: read admin, teacher of class, or own published"
  on public.test_results for select
  to authenticated
  using (
    public.is_admin()
    or public.is_teacher_of_class(class_id)
    or (student_id = auth.uid() and published)
  );

drop policy if exists "test_results: write admin or teacher of class" on public.test_results;
create policy "test_results: write admin or teacher of class"
  on public.test_results for all
  to authenticated
  using (public.is_admin() or public.is_teacher_of_class(class_id))
  with check (public.is_admin() or public.is_teacher_of_class(class_id));

grant select, insert, update, delete
  on public.test_results
  to authenticated;
