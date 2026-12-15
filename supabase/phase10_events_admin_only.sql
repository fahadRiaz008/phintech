-- ============================================================
-- Phintech Phase 10 — Events are Admin-only (2026-12-15)
-- Run ONCE in the Supabase SQL Editor ("Run without RLS").
--
-- Teachers now only VIEW events (their tab is "Events & Exams");
-- only the Admin adds/edits/deletes events. The app already
-- removed the teacher Add Event button; this locks it in the
-- database too. Reading events is unchanged. Safe to re-run.
-- ============================================================

drop policy if exists "events: insert admin or teacher" on public.events;
drop policy if exists "events: insert admin only" on public.events;
create policy "events: insert admin only"
  on public.events for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "events: update admin or creator" on public.events;
drop policy if exists "events: update admin only" on public.events;
create policy "events: update admin only"
  on public.events for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "events: delete admin or creator" on public.events;
drop policy if exists "events: delete admin only" on public.events;
create policy "events: delete admin only"
  on public.events for delete
  to authenticated
  using (public.is_admin());
