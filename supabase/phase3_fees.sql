-- ============================================================
-- Phintech LMS — Phase 3: Fees
-- Tables: fee_vouchers, fee_payments
-- Plan: docs/supabase_schema_plan.md (Phase 3)
--
-- RUN THIS AFTER Phase 2 (supabase/phase2_teaching.sql), same way:
-- Supabase Dashboard -> SQL Editor -> paste -> Run.
-- It is safe to run more than once.
--
-- What it unlocks: the Student "Fee & Payments" screen stops
-- showing its hardcoded voucher (VCH-2026-1004, Oct 2026,
-- Rs 5,300) and reads real vouchers + payment history instead.
-- Admin creates the vouchers; a student sees only their own.
-- ============================================================

-- ------------------------------------------------------------
-- Helper (security definer, so RLS policies can check
-- assignments without recursive policy checks)
-- ------------------------------------------------------------
create or replace function public.is_teacher_of_student(p_student_id uuid)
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
    where s.profile_id = p_student_id
      and tc.teacher_id = auth.uid()
  )
$$;

-- ------------------------------------------------------------
-- 11. fee_vouchers — admin writes, student reads own,
--     teacher reads students of their assigned classes
-- ------------------------------------------------------------
create table if not exists public.fee_vouchers (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles (id) on delete cascade,
  voucher_no text not null unique,
  month text not null,
  issue_date date,
  due_date date,
  tuition_fee int not null default 0,
  exam_fee int not null default 0,
  lab_charges int not null default 0,
  discount int not null default 0,
  status text not null default 'unpaid'
    check (status in ('paid', 'unpaid', 'overdue')),
  created_at timestamptz not null default now()
);

create index if not exists fee_vouchers_student_idx
  on public.fee_vouchers (student_id, month);

alter table public.fee_vouchers enable row level security;

drop policy if exists "fee_vouchers: read own, teacher of student, or admin" on public.fee_vouchers;
create policy "fee_vouchers: read own, teacher of student, or admin"
  on public.fee_vouchers for select
  to authenticated
  using (
    student_id = auth.uid()
    or public.is_admin()
    or public.is_teacher_of_student(student_id)
  );

drop policy if exists "fee_vouchers: write admin only" on public.fee_vouchers;
create policy "fee_vouchers: write admin only"
  on public.fee_vouchers for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ------------------------------------------------------------
-- 12. fee_payments — one row per payment against a voucher
--     (a voucher can have more than one, e.g. part payments)
-- ------------------------------------------------------------
create table if not exists public.fee_payments (
  id uuid primary key default gen_random_uuid(),
  voucher_id uuid not null references public.fee_vouchers (id) on delete cascade,
  paid_date date not null default current_date,
  amount int not null check (amount > 0),
  payment_method text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists fee_payments_voucher_idx
  on public.fee_payments (voucher_id, paid_date);

alter table public.fee_payments enable row level security;

drop policy if exists "fee_payments: read own voucher, teacher of student, or admin" on public.fee_payments;
create policy "fee_payments: read own voucher, teacher of student, or admin"
  on public.fee_payments for select
  to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.fee_vouchers v
      where v.id = voucher_id
        and (
          v.student_id = auth.uid()
          or public.is_teacher_of_student(v.student_id)
        )
    )
  );

drop policy if exists "fee_payments: insert admin or own voucher" on public.fee_payments;
create policy "fee_payments: insert admin or own voucher"
  on public.fee_payments for insert
  to authenticated
  with check (
    public.is_admin()
    or exists (
      select 1 from public.fee_vouchers v
      where v.id = voucher_id
        and v.student_id = auth.uid()
    )
  );

drop policy if exists "fee_payments: update admin only" on public.fee_payments;
create policy "fee_payments: update admin only"
  on public.fee_payments for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "fee_payments: delete admin only" on public.fee_payments;
create policy "fee_payments: delete admin only"
  on public.fee_payments for delete
  to authenticated
  using (public.is_admin());

-- ------------------------------------------------------------
-- Grants (RLS still applies on top of these)
-- ------------------------------------------------------------
grant select, insert, update, delete
  on public.fee_vouchers, public.fee_payments
  to authenticated;

grant execute on function public.is_teacher_of_student(uuid) to authenticated;

-- ============================================================
-- After running this:
-- All 12 tables from the schema plan are live (Phase 1 + 1b + 1c
-- + 2 + 3). Next step: wire StdFeeController to these tables so
-- the Fee screen reads the student's real vouchers and history,
-- and add an admin screen to issue vouchers.
-- ============================================================

-- ------------------------------------------------------------
-- Student online payment (added 2026-12-12, before first run)
-- RLS above lets only Admin UPDATE fee_vouchers, so a student
-- tapping "Pay Now" could insert the payment row but the
-- voucher status update was silently filtered out — the bill
-- stayed "unpaid" and could be paid twice. This security
-- definer function does both steps atomically for the
-- student's own unpaid voucher only; amounts come from the
-- voucher itself, never from the caller.
-- ------------------------------------------------------------
create or replace function public.pay_my_fee_voucher(
  p_voucher_id uuid,
  p_method text default 'Online (Card/Wallet)'
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_total int;
begin
  select tuition_fee + exam_fee + lab_charges - discount
    into v_total
  from public.fee_vouchers
  where id = p_voucher_id
    and student_id = auth.uid()
    and status <> 'paid'
  for update;

  if not found then
    raise exception 'Voucher not found or already paid';
  end if;

  if v_total <= 0 then
    raise exception 'Voucher total is not payable';
  end if;

  insert into public.fee_payments (voucher_id, amount, payment_method)
  values (p_voucher_id, v_total, coalesce(nullif(p_method, ''), 'Online (Card/Wallet)'));

  update public.fee_vouchers
  set status = 'paid'
  where id = p_voucher_id;
end;
$$;

grant execute on function public.pay_my_fee_voucher(uuid, text) to authenticated;
