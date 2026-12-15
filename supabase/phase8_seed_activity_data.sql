-- ============================================================
-- Phintech LMS — Phase 8: Demo ACTIVITY data (mock data
-- everywhere, for testing)
--
-- HOW TO RUN: Supabase Dashboard -> SQL Editor -> paste this
-- whole file -> Run. If Supabase asks, choose
-- "Run without RLS" (policies already exist; the SQL editor
-- bypasses RLS anyway). Run AFTER phase7_seed_demo_data.sql
-- (it needs the 12 demo teachers + 120 demo students).
--
-- Safe to re-run: every insert skips rows that already exist,
-- and nothing real is overwritten (attendance/results use
-- ON CONFLICT DO NOTHING; timetable/homework/events/exams/fees
-- check first). Running it again on a later day tops up the
-- recent attendance/homework window.
--
-- WHAT IT CREATES (demo students = admission_no ADM-2026-*)
--   * Attendance: last 15 school days (Sundays skipped) for all
--     120 demo students, ~88% Present, rest Absent/Leave,
--     marked by a teacher assigned to that class.
--   * Timetable: Mon-Fri (the table only allows day 1-5),
--     6 periods a day for every class Nursery-Class 10, each
--     period taught by that subject's demo teacher. Subjects
--     rotate per class so no teacher is double-booked in the
--     same slot. Rooms are marked 'Demo Room N'.
--   * Results: 3 published tests x 4 subjects per student with
--     a realistic marks spread.
--   * Homework: today + 3 recent days, a few subjects per class
--     (titles start with 'Demo homework:').
--   * Events: 3 upcoming whole-school events.
--   * Exams: 3 upcoming exams per class (room 'Demo Hall').
--   * Fees: vouchers for last month + this month for every demo
--     student (amounts from fee_structures when set), a mix of
--     paid/unpaid, with payment rows for the paid ones.
--     Voucher numbers contain '-DEMO-'.
--
-- BEFORE REAL SCHOOL USE: run the cleanup block at the bottom
-- (and the phase7 cleanup) to remove all demo data.
-- ============================================================

-- Demo people, resolved once ----------------------------------
drop table if exists demo_students;
create temp table demo_students as
select s.profile_id as student_id, s.class_id, s.admission_no,
       s.roll_number, c.name as class_name
from public.students s
join public.classes c on c.id = s.class_id
where s.admission_no like 'ADM-2026-%';

drop table if exists demo_teachers;
create temp table demo_teachers as
select t.profile_id as teacher_id, t.subject
from public.teachers t
join public.profiles p on p.id = t.profile_id
where p.email in (
  'fatima.zahra@gmail.com', 'muhammad.imran@gmail.com',
  'ali.hassan@gmail.com', 'ayesha.khan@gmail.com',
  'usman.tariq@gmail.com', 'zainab.ali@gmail.com',
  'hassan.raza@gmail.com', 'bilal.ahmed@gmail.com',
  'maryam.aslam@gmail.com', 'hamza.sheikh@gmail.com',
  'hira.shahid@gmail.com', 'omar.farooq@gmail.com'
);

-- ============================================================
-- 1. Attendance — last 15 school days (skip Sundays)
-- ============================================================
with school_days as (
  select d::date as day
  from generate_series(current_date - 24, current_date, interval '1 day') d
  where extract(dow from d) <> 0          -- 0 = Sunday
  order by d desc
  limit 15
),
class_marker as (
  -- One assigned teacher per class to be marked_by.
  select distinct on (tc.class_id) tc.class_id, tc.teacher_id
  from public.teacher_classes tc
  join demo_teachers dt on dt.teacher_id = tc.teacher_id
  order by tc.class_id, tc.teacher_id
)
insert into public.attendance (student_id, class_id, date, status, marked_by)
select
  ds.student_id,
  ds.class_id,
  sd.day,
  case
    when h < 88 then 'Present'
    when h < 95 then 'Absent'
    else 'Leave'
  end,
  cm.teacher_id
from demo_students ds
cross join school_days sd
join class_marker cm on cm.class_id = ds.class_id
cross join lateral (
  select abs(hashtext(ds.student_id::text || sd.day::text)) % 100 as h
) r
on conflict (student_id, date) do nothing;

-- ============================================================
-- 2. Timetable — Mon-Fri, 6 periods, every class.
--    Subject index = (class_index + day + period) mod 12, so in
--    any slot all 12 classes have different subjects and no
--    subject teacher is in two rooms at once.
-- ============================================================
with subjects as (
  select * from (values
    (0, 'English'), (1, 'Urdu'), (2, 'Mathematics'), (3, 'Science'),
    (4, 'Physics'), (5, 'Chemistry'), (6, 'Biology'), (7, 'Computer'),
    (8, 'Islamiyat'), (9, 'Social Studies'), (10, 'Art'),
    (11, 'Physical Education')
  ) as v(idx, subject)
),
class_list as (
  select c.id, c.name,
         (row_number() over (order by
            case c.name when 'Nursery' then 0 when 'Prep' then 1
            else 1 + substring(c.name from 7)::int end) - 1) as idx
  from public.classes c
),
periods as (
  select * from (values
    (1, time '08:00', time '08:40'),
    (2, time '08:40', time '09:20'),
    (3, time '09:20', time '10:00'),
    (4, time '10:20', time '11:00'),
    (5, time '11:00', time '11:40'),
    (6, time '11:40', time '12:20')
  ) as v(period_no, start_time, end_time)
),
slots as (
  select cl.id as class_id, cl.idx as class_idx, day, p.period_no,
         p.start_time, p.end_time,
         s.subject, dt.teacher_id
  from class_list cl
  cross join generate_series(1, 5) as day
  cross join periods p
  join subjects s
    on s.idx = (cl.idx + day + p.period_no) % 12
  left join demo_teachers dt on dt.subject = s.subject
)
insert into public.timetable_entries
  (class_id, day_of_week, period_no, start_time, end_time, subject, room, teacher_id)
select class_id, day, period_no, start_time, end_time, subject,
       'Demo Room ' || (class_idx + 1), teacher_id
from slots sl
where not exists (
  select 1 from public.timetable_entries te
  where te.class_id = sl.class_id
    and te.day_of_week = sl.day
    and te.period_no = sl.period_no
);

-- ============================================================
-- 3. Results — 3 published tests x 4 subjects, realistic spread
-- ============================================================
with tests as (
  select * from (values
    ('Chapter Test 1', current_date - 14, 50),
    ('Monthly Test',   current_date - 7,  100),
    ('Chapter Test 2', current_date - 2,  50)
  ) as v(test_name, test_date, total_marks)
),
subjects as (
  select unnest(array['English', 'Urdu', 'Mathematics', 'Science']) as subject
)
insert into public.test_results
  (student_id, class_id, subject, test_name, total_marks,
   obtained_marks, test_date, published, created_by)
select
  ds.student_id, ds.class_id, sub.subject, t.test_name, t.total_marks,
  greatest(0, least(t.total_marks,
    round(t.total_marks * (0.42 + (h % 57) / 100.0))::int)),
  t.test_date, true, dt.teacher_id
from demo_students ds
cross join tests t
cross join subjects sub
left join demo_teachers dt on dt.subject = sub.subject
cross join lateral (
  select abs(hashtext(ds.student_id::text || sub.subject || t.test_name)) as h
) r
on conflict (student_id, subject, test_name, test_date) do nothing;

-- ============================================================
-- 4. Homework — today + 3 recent days, 3 subjects per class/day
--    (created_at is the day it was given; that is what the
--    student homework-by-date screen groups on)
-- ============================================================
with days as (
  select unnest(array[0, 1, 3, 5]) as days_ago
),
subjects as (
  select * from (values
    (0, 'English',     'Demo homework: Read the lesson and write 10 new words with meanings.'),
    (1, 'Mathematics', 'Demo homework: Solve the exercise questions in your notebook.'),
    (2, 'Urdu',        'Demo homework: Write the summary of today''s lesson.')
  ) as v(idx, subject, title)
),
class_list as (
  select c.id,
         (row_number() over (order by
            case c.name when 'Nursery' then 0 when 'Prep' then 1
            else 1 + substring(c.name from 7)::int end) - 1) as idx
  from public.classes c
),
rows_to_add as (
  select cl.id as class_id, sub.subject, sub.title,
         dt.teacher_id,
         ((current_date - d.days_ago) + time '09:00')::timestamptz as given_at
  from class_list cl
  cross join days d
  join subjects sub on sub.idx <> (cl.idx + d.days_ago) % 3  -- 2 subjects/day
  left join demo_teachers dt on dt.subject = sub.subject
  where extract(dow from current_date - d.days_ago) <> 0
)
insert into public.homework
  (class_id, teacher_id, subject, title, description, due_date, created_at)
select class_id, teacher_id, subject, title,
       'Demo homework seeded for testing.', null, given_at
from rows_to_add r
where r.teacher_id is not null
  and not exists (
    select 1 from public.homework hw
    where hw.class_id = r.class_id
      and hw.title = r.title
      and hw.created_at::date = r.given_at::date
  );

-- ============================================================
-- 5. Events — upcoming whole-school events
--    (created_by: an admin if one exists, else a demo teacher)
-- ============================================================
with creator as (
  select coalesce(
    (select id from public.profiles where role = 'admin' limit 1),
    (select teacher_id from demo_teachers limit 1)
  ) as id
),
events_to_add as (
  select * from (values
    ('Demo: Science Exhibition', current_date + 7,  time '09:00', time '12:00', 'School Hall', 'Other'),
    ('Demo: Parent-Teacher Meeting', current_date + 14, time '10:00', time '13:00', 'School Hall', 'Meeting'),
    ('Demo: Sports Day', current_date + 21, time '08:30', time '12:30', 'School Ground', 'Other')
  ) as v(title, event_date, start_time, end_time, location, event_type)
)
insert into public.events
  (title, event_date, start_time, end_time, location, event_type, class_id, created_by)
select e.title, e.event_date, e.start_time, e.end_time, e.location,
       e.event_type, null, c.id
from events_to_add e cross join creator c
where c.id is not null
  and not exists (select 1 from public.events ev where ev.title = e.title);

-- ============================================================
-- 6. Exams — 3 upcoming exams per class
-- ============================================================
with exam_plan as (
  select * from (values
    ('English',     current_date + 10),
    ('Mathematics', current_date + 12),
    ('Science',     current_date + 14)
  ) as v(subject, exam_date)
)
insert into public.exams
  (class_id, subject, exam_date, start_time, end_time, room, exam_type, created_by)
select ds.class_id, ep.subject, ep.exam_date,
       time '09:00', time '11:00', 'Demo Hall', 'Written', dt.teacher_id
from (select distinct class_id from demo_students) ds
cross join exam_plan ep
left join demo_teachers dt on dt.subject = ep.subject
where dt.teacher_id is not null
  and not exists (
    select 1 from public.exams ex
    where ex.class_id = ds.class_id
      and ex.subject = ep.subject
      and ex.exam_date = ep.exam_date
  );

-- ============================================================
-- 7. Fees — last month + this month vouchers, mix paid/unpaid,
--    payment rows for paid vouchers. Amounts come from
--    fee_structures when the class has one.
-- ============================================================
with months as (
  select * from (values
    (date_trunc('month', current_date)::date, 65),
    ((date_trunc('month', current_date) - interval '1 month')::date, 90)
  ) as v(month_start, paid_percent)
),
vouchers as (
  select
    ds.student_id,
    'VCH-' || to_char(m.month_start, 'YYYY') || '-' ||
      upper(to_char(m.month_start, 'Mon')) || '-DEMO-' ||
      right(ds.admission_no, 4) as voucher_no,
    to_char(m.month_start, 'FMMonth YYYY') as month_label,
    m.month_start as issue_date,
    (m.month_start + 9) as due_date,
    coalesce(fs.tuition_fee, 4500) as tuition_fee,
    coalesce(fs.exam_fee, 500) as exam_fee,
    coalesce(fs.lab_charges, 300) as lab_charges,
    case
      when abs(hashtext(ds.student_id::text || m.month_start::text)) % 100
           < m.paid_percent then 'paid'
      when current_date > m.month_start + 9 then 'overdue'
      else 'unpaid'
    end as status
  from demo_students ds
  cross join months m
  left join public.fee_structures fs on fs.class_id = ds.class_id
)
insert into public.fee_vouchers
  (student_id, voucher_no, month, issue_date, due_date,
   tuition_fee, exam_fee, lab_charges, discount, status)
select student_id, voucher_no, month_label, issue_date, due_date,
       tuition_fee, exam_fee, lab_charges, 0, status
from vouchers
on conflict (voucher_no) do nothing;

insert into public.fee_payments (voucher_id, paid_date, amount, payment_method)
select v.id,
       least(current_date, v.issue_date + 4),
       v.tuition_fee + v.exam_fee + v.lab_charges - v.discount,
       'Cash'
from public.fee_vouchers v
where v.voucher_no like '%-DEMO-%'
  and v.status = 'paid'
  and not exists (
    select 1 from public.fee_payments fp where fp.voucher_id = v.id
  );

-- ============================================================
-- CLEANUP (run before real school use — uncomment and run)
-- Removes ONLY the demo activity data seeded above.
-- ============================================================
-- delete from public.fee_payments
--   where voucher_id in (select id from public.fee_vouchers
--                        where voucher_no like '%-DEMO-%');
-- delete from public.fee_vouchers where voucher_no like '%-DEMO-%';
-- delete from public.exams where room = 'Demo Hall';
-- delete from public.events where title like 'Demo: %';
-- delete from public.homework where title like 'Demo homework:%';
-- delete from public.test_results
--   where test_name in ('Chapter Test 1', 'Monthly Test', 'Chapter Test 2')
--     and student_id in (select profile_id from public.students
--                        where admission_no like 'ADM-2026-%');
-- delete from public.timetable_entries where room like 'Demo Room %';
-- delete from public.attendance
--   where student_id in (select profile_id from public.students
--                        where admission_no like 'ADM-2026-%');
