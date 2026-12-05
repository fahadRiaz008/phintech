-- ============================================================
-- Phintech LMS — Phase 1b: full record fields
-- Adds professional record columns to teachers and students.
--
-- RUN THIS AFTER Phase 1 (supabase/phase1_core.sql), same way:
-- Supabase Dashboard -> SQL Editor -> paste -> Run.
-- Safe to run more than once (ADD COLUMN IF NOT EXISTS).
-- ============================================================

-- Teacher record: contact, qualification, experience, joining
alter table public.teachers
  add column if not exists phone text not null default '',
  add column if not exists qualification text not null default '',
  add column if not exists experience_years int,
  add column if not exists gender text not null default '',
  add column if not exists address text not null default '',
  add column if not exists joining_date date;

-- Student record: guardian + personal details
alter table public.students
  add column if not exists father_name text not null default '',
  add column if not exists guardian_phone text not null default '',
  add column if not exists address text not null default '',
  add column if not exists date_of_birth date,
  add column if not exists gender text not null default '';
