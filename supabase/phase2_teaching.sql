-- ============================================================
-- Phintech LMS — Phase 2: Teaching data
-- Tables: homework, timetable_entries, exams, events, attendance
-- Plan: docs/supabase_schema_plan.md
--
-- RUN THIS AFTER Phase 1 (supabase/phase1_core.sql), same way:
-- Supabase Dashboard -> SQL Editor -> paste -> Run.
-- It is safe to run more than once.
-- ============================================================

-- ------------------------------------------------------------
-- Helpers (security definer, so RLS policies can check
-- assignments without recursive policy checks)
-- ------------------------------------------------------------
create or replace function public.my_class_id()
returns uuid
language sql
security definer
set search_path = public
stable
as $$
  select class_id from public.students where profile_id = auth.uid()
$$;

create or replace function public.is_teacher_of_class(p_class_id uuid)
returns boolean
language sql
security definer
set search_path = public
stable
as $$
  select exists (
    select 1 from public.teacher_classes tc
    where tc.teacher_id = auth.uid()
      and tc.class_id = p_class_id
  )
$$;

-- ------------------------------------------------------------
-- 6. homework — teacher writes, student reads own class
-- ------------------------------------------------------------
create table if not exists public.homework (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes (id) on delete cascade,
  teacher_id uuid not null references public.profiles (id) on delete cascade,
  subject text not null,
  title text not null,
  description text not null default '',
  due_date date,
  created_at timestamptz not null default now()
);

create index if not exists homework_class_idx
  on public.homework (class_id, due_date);

alter table public.homework enable row level security;

drop policy if exists "homework: read admin, teacher of class, or own class" on public.homework;
create policy "homework: read admin, teacher of class, or own class"
  on public.homework for select
  to authenticated
  using (
    public.is_admin()
    or public.is_teacher_of_class(class_id)
    or class_id = public.my_class_id()
  );

drop policy if exists "homework: write admin or teacher of class" on public.homework;
create policy "homework: write admin or teacher of class"
  on public.homework for all
  to authenticated
  using (public.is_admin() or public.is_teacher_of_class(class_id))
  with check (public.is_admin() or public.is_teacher_of_class(class_id));

-- ------------------------------------------------------------
-- 7. timetable_entries
-- ------------------------------------------------------------
create table if not exists public.timetable_entries (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes (id) on delete cascade,
  day_of_week int not null check (day_of_week between 1 and 5),
  period_no int not null check (period_no > 0),
  start_time time not null,
  end_time time not null,
  subject text not null,
  room text not null default '',
  teacher_id uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists timetable_class_idx
  on public.timetable_entries (class_id, day_of_week, period_no);

alter table public.timetable_entries enable row level security;

drop policy if exists "timetable: read admin, teacher of class, or own class" on public.timetable_entries;
create policy "timetable: read admin, teacher of class, or own class"
  on public.timetable_entries for select
  to authenticated
  using (
    public.is_admin()
    or public.is_teacher_of_class(class_id)
    or class_id = public.my_class_id()
  );

-- Timetable management is Admin-only (Phase 5); teachers and
-- students only read it.
drop policy if exists "timetable: write admin or teacher of class" on public.timetable_entries;
drop policy if exists "timetable: write admin only" on public.timetable_entries;
create policy "timetable: write admin only"
  on public.timetable_entries for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ------------------------------------------------------------
-- 8. exams (date sheet)
-- ------------------------------------------------------------
create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes (id) on delete cascade,
  subject text not null,
  exam_date date not null,
  start_time time not null,
  end_time time not null,
  room text not null default '',
  exam_type text not null default 'Written'
    check (exam_type in ('Written', 'Practical')),
  created_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists exams_class_idx
  on public.exams (class_id, exam_date);

alter table public.exams enable row level security;

drop policy if exists "exams: read admin, teacher of class, or own class" on public.exams;
create policy "exams: read admin, teacher of class, or own class"
  on public.exams for select
  to authenticated
  using (
    public.is_admin()
    or public.is_teacher_of_class(class_id)
    or class_id = public.my_class_id()
  );

drop policy if exists "exams: write admin or teacher of class" on public.exams;
create policy "exams: write admin or teacher of class"
  on public.exams for all
  to authenticated
  using (public.is_admin() or public.is_teacher_of_class(class_id))
  with check (public.is_admin() or public.is_teacher_of_class(class_id));

-- ------------------------------------------------------------
-- 9. events (school calendar)
--    class_id null = whole school, otherwise one class only
-- ------------------------------------------------------------
create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  event_date date not null,
  start_time time,
  end_time time,
  location text not null default '',
  event_type text not null default 'Other'
    check (event_type in ('Meeting', 'Holiday', 'Exam', 'Other')),
  class_id uuid references public.classes (id) on delete cascade,
  created_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists events_date_idx
  on public.events (event_date);

alter table public.events enable row level security;

drop policy if exists "events: read school-wide or own class" on public.events;
create policy "events: read school-wide or own class"
  on public.events for select
  to authenticated
  using (
    public.is_admin()
    or class_id is null
    or public.is_teacher_of_class(class_id)
    or class_id = public.my_class_id()
  );

drop policy if exists "events: insert admin or teacher" on public.events;
create policy "events: insert admin or teacher"
  on public.events for insert
  to authenticated
  with check (public.is_admin() or public.my_role() = 'teacher');

drop policy if exists "events: update admin or creator" on public.events;
create policy "events: update admin or creator"
  on public.events for update
  to authenticated
  using (public.is_admin() or created_by = auth.uid())
  with check (public.is_admin() or created_by = auth.uid());

drop policy if exists "events: delete admin or creator" on public.events;
create policy "events: delete admin or creator"
  on public.events for delete
  to authenticated
  using (public.is_admin() or created_by = auth.uid());

-- ------------------------------------------------------------
-- 10. attendance
-- ------------------------------------------------------------
create table if not exists public.attendance (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles (id) on delete cascade,
  class_id uuid not null references public.classes (id) on delete cascade,
  date date not null,
  status text not null check (status in ('Present', 'Absent', 'Leave')),
  marked_by uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (student_id, date)
);

create index if not exists attendance_class_idx
  on public.attendance (class_id, date);
create index if not exists attendance_student_idx
  on public.attendance (student_id, date);

alter table public.attendance enable row level security;

drop policy if exists "attendance: read own, teacher of class, or admin" on public.attendance;
create policy "attendance: read own, teacher of class, or admin"
  on public.attendance for select
  to authenticated
  using (
    student_id = auth.uid()
    or public.is_admin()
    or public.is_teacher_of_class(class_id)
  );

drop policy if exists "attendance: write admin or teacher of class" on public.attendance;
create policy "attendance: write admin or teacher of class"
  on public.attendance for all
  to authenticated
  using (public.is_admin() or public.is_teacher_of_class(class_id))
  with check (public.is_admin() or public.is_teacher_of_class(class_id));

-- ------------------------------------------------------------
-- Grants (RLS still applies on top of these)
-- ------------------------------------------------------------
grant select, insert, update, delete
  on public.homework, public.timetable_entries, public.exams,
     public.events, public.attendance
  to authenticated;

grant execute on function public.my_class_id() to authenticated;
grant execute on function public.is_teacher_of_class(uuid) to authenticated;

-- ============================================================
-- After running this:
-- Phase 1 + Phase 2 tables are all live. Next step: wire the
-- Teacher and Student controllers to these tables (homework,
-- timetable, exams, events, attendance), then Phase 3 fees.
-- ============================================================
