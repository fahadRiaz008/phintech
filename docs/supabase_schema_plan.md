# Phintech LMS — Supabase Schema Plan

Goal: replace all hardcoded dummy data in the controllers with one shared
Supabase database, so what Admin assigns and Teacher schedules is exactly
what Students see. App roles: `admin`, `teacher`, `student`.

Conventions for every table: `id uuid primary key default gen_random_uuid()`,
`created_at timestamptz default now()`, Row Level Security (RLS) enabled.

---

## Phase 1 — Core (users, classes, assignments)

### 1. profiles — one row per login user
| column | type | notes |
|---|---|---|
| id | uuid PK | references `auth.users(id)` |
| full_name | text | |
| email | text unique | |
| role | text | check: `admin` / `teacher` / `student` |
| created_at | timestamptz | |

Created automatically by a trigger on `auth.users` insert (reads the role
chosen on the signup screen from user metadata). Login flow becomes:
Supabase Auth sign-in → fetch `profiles.role` → open that role's dashboard
(replaces the role toggle being trusted on its own).

### 2. classes
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| name | text unique | `Nursery`, `Prep`, `Class 1` … `Class 10` |
| created_at | timestamptz | |

Seeded once with the 12 existing class names from `ClassesController`.

### 3. teachers — extra info for users with role `teacher`
| column | type | notes |
|---|---|---|
| profile_id | uuid PK | references `profiles(id)` |
| subject | text | |

### 4. students — extra info for users with role `student`
| column | type | notes |
|---|---|---|
| profile_id | uuid PK | references `profiles(id)` |
| class_id | uuid FK | references `classes(id)` — the student's one class |
| roll_number | text | |
| admission_no | text unique | the "Student ID" from the signup form |
| admission_date | date | default today |

### 5. teacher_classes — Admin's class assignments
| column | type | notes |
|---|---|---|
| teacher_id | uuid FK | references `profiles(id)` |
| class_id | uuid FK | references `classes(id)` |
| created_at | timestamptz | |
| | | PK (teacher_id, class_id) — no duplicate assignments |

Teacher panel rule: a teacher only ever queries classes joined through
`teacher_classes where teacher_id = auth.uid()` — this is what makes
"teacher sees only their own assigned classes" real.

## Phase 2 — Teaching data (teacher writes, student reads)

### 6. homework
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| class_id | uuid FK | references `classes(id)` |
| teacher_id | uuid FK | references `profiles(id)` — creator |
| subject | text | |
| title | text | |
| description | text | |
| due_date | date | |
| created_at | timestamptz | |

Replaces BOTH hardcoded homework lists (teacher + student controllers
merge into this one table). Student query: `class_id = my class`.
Teacher CRUD: full, but only for their assigned classes.

### 7. timetable_entries
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| class_id | uuid FK | references `classes(id)` |
| day_of_week | int | 1 = Monday … 5 = Friday |
| period_no | int | |
| start_time | time | |
| end_time | time | |
| subject | text | |
| room | text | |
| teacher_id | uuid FK | references `profiles(id)`, nullable |

Replaces the duplicated timetable maps in both timetable controllers.

### 8. exams (date sheet)
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| class_id | uuid FK | references `classes(id)` |
| subject | text | |
| exam_date | date | |
| start_time | time | |
| end_time | time | |
| room | text | |
| exam_type | text | `Written` / `Practical` |
| created_by | uuid FK | references `profiles(id)` — the scheduling teacher |
| created_at | timestamptz | |

Teacher schedules → shows on the student dashboard for that class.

### 9. events (school calendar)
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| title | text | |
| event_date | date | |
| start_time | time, nullable | null = all day |
| end_time | time, nullable | |
| location | text | |
| event_type | text | `Meeting` / `Holiday` / `Exam` / `Other` |
| class_id | uuid FK, nullable | null = whole school |
| created_by | uuid FK | references `profiles(id)` |
| created_at | timestamptz | |

Replaces the hardcoded calendar events map.

### 10. attendance
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| student_id | uuid FK | references `profiles(id)` |
| class_id | uuid FK | references `classes(id)` |
| date | date | |
| status | text | check: `Present` / `Absent` / `Leave` |
| marked_by | uuid FK | references `profiles(id)` — teacher |
| | | unique (student_id, date) |

Replaces the in-memory attendance map in `ClassStudentsController`;
student dashboard attendance % is computed from this table.

## Phase 3 — Fees (student app already has the UI)

### 11. fee_vouchers
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| student_id | uuid FK | references `profiles(id)` |
| voucher_no | text unique | e.g. `VCH-2026-1004` |
| month | text | e.g. `October 2026` |
| issue_date | date | |
| due_date | date | |
| tuition_fee | int | |
| exam_fee | int | |
| lab_charges | int | |
| discount | int | default 0 |
| status | text | `paid` / `unpaid` / `overdue` |

### 12. fee_payments
| column | type | notes |
|---|---|---|
| id | uuid PK | |
| voucher_id | uuid FK | references `fee_vouchers(id)` |
| paid_date | date | |
| amount | int | |
| payment_method | text | |

---

## RLS policy summary (applies to every table)

- **Admin** (profile role = `admin`): full read/write on all tables.
- **Teacher**: read all `classes`; read/write `homework`, `exams`,
  `events`, `attendance` only where the class is in their
  `teacher_classes`; read `students` of their assigned classes only.
- **Student**: read `homework`, `timetable_entries`, `exams`, `events`
  for their own class (plus whole-school events); read their own
  `attendance` and `fee_vouchers` / `fee_payments`; no writes except
  fee payment status flow.
- Everyone can read/update only their own `profiles` row (admin: all).

Implemented with a helper: `public.my_role()` returning the caller's role
from `profiles`, used inside policies.

## How existing screens map to tables

| Screen / controller today | Table(s) | Change |
|---|---|---|
| AuthController (fake login) | `auth.users` + `profiles` | Real Supabase Auth; route by profile role |
| Admin: Manage Teachers | `profiles` + `teachers` + `teacher_classes` | CRUD on real rows |
| Admin: Manage Students / Admissions | `profiles` + `students` | Admission creates the student record + class |
| Admin: Manage Classes | `classes` | CRUD |
| Admin: Assign Classes | `teacher_classes` | Insert/delete assignment rows |
| Admin: Events & Exams overview | `events` + `exams` | Read-only, already the plan |
| Teacher: Classes / Class Students | `teacher_classes` + `students` + `attendance` | Only assigned classes; attendance saves |
| Teacher: Homework (add/list) | `homework` | CRUD, filtered by assigned classes |
| Teacher: Calendar / DateSheet / Timetable | `events` / `exams` / `timetable_entries` | Add create flows; read from DB |
| Student: Dashboard / Homework / Timetable / DateSheet | `homework` / `timetable_entries` / `exams` / `events` | Read own class only |
| Student: Fee | `fee_vouchers` + `fee_payments` | Real vouchers + payment history |

## Notes / decisions

- **Admin admitting a student:** creating a *login* for someone else from
  the app needs a Supabase Edge Function using the service-role key
  (the app itself must never hold that key). Phase 1 can create the
  student record first; login creation via Edge Function is a Phase 1.5
  step. Same for admin creating teacher logins.
- No file storage is needed yet (no photo/document uploads in the UI).
- Realtime is optional later (e.g. homework appearing instantly).
- Build order: Phase 1 → wire Admin + Auth → Phase 2 → wire Teacher +
  Student → Phase 3 fees.
