-- =====================================================================
-- Phintech LMS — Phase 1c: profile pictures (avatars)
-- Run AFTER phase1_core.sql, in the Supabase SQL Editor.
-- Safe to re-run.
--
-- Adds profiles.avatar_url and a public "avatars" storage bucket.
-- Each user uploads exactly one file named "<their-user-id>.jpg",
-- enforced by the storage policies below. The bucket is public so
-- the app can show photos with a plain URL (school profile photos).
-- =====================================================================

alter table public.profiles
  add column if not exists avatar_url text;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

drop policy if exists "avatars: public read" on storage.objects;
create policy "avatars: public read"
  on storage.objects for select
  using (bucket_id = 'avatars');

drop policy if exists "avatars: upload own" on storage.objects;
create policy "avatars: upload own"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and name = auth.uid()::text || '.jpg'
  );

drop policy if exists "avatars: update own" on storage.objects;
create policy "avatars: update own"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'avatars'
    and name = auth.uid()::text || '.jpg'
  );

drop policy if exists "avatars: delete own" on storage.objects;
create policy "avatars: delete own"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and name = auth.uid()::text || '.jpg'
  );
