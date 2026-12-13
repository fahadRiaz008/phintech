-- ============================================================
-- Phintech Phase 3b — Class-wise fee structures (2026-12-13)
-- Run this ONCE in the Supabase SQL Editor.
--
-- One row per class: the Admin sets each class's tuition, exam
-- and lab amounts once (Admin -> Fees -> Fee Structure), and
-- Generate Fees then bills every class at its own structure —
-- Nursery can be cheaper than Class 10.
-- ============================================================

create table if not exists public.fee_structures (
  class_id uuid primary key references public.classes (id) on delete cascade,
  tuition_fee int not null default 0,
  exam_fee int not null default 0,
  lab_charges int not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.fee_structures enable row level security;

drop policy if exists "fee_structures: admin all" on public.fee_structures;
create policy "fee_structures: admin all"
  on public.fee_structures for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

grant select, insert, update, delete on public.fee_structures to authenticated;

-- Seed every class with the current default amounts so the
-- Admin only edits what differs.
insert into public.fee_structures (class_id, tuition_fee, exam_fee, lab_charges)
select id, 4500, 500, 300 from public.classes
on conflict (class_id) do nothing;
