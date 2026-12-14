-- ============================================================
-- Phintech Phase 5: timetable management is Admin-only
-- ============================================================
-- Run in Supabase Dashboard -> SQL Editor -> paste -> Run.
-- Safe to run more than once.
--
-- Before this, a teacher could add / edit / delete periods for
-- their assigned classes. Now only the Admin manages the
-- timetable; teachers and students keep read access exactly as
-- before (the select policy is unchanged).
-- ============================================================

drop policy if exists "timetable: write admin or teacher of class"
  on public.timetable_entries;
drop policy if exists "timetable: write admin only"
  on public.timetable_entries;
create policy "timetable: write admin only"
  on public.timetable_entries for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());
