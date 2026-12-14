-- ============================================================
-- Phintech Phase 6: in-app notifications
-- ============================================================
-- Run in Supabase Dashboard -> SQL Editor -> paste -> Run.
-- Safe to run more than once (idempotent). Run AFTER Phase 1
-- (profiles / students / teacher_classes) and Phase 2
-- (is_teacher_of_class helper).
--
-- Design decisions
-- ----------------
-- * One row per recipient in `notifications`. A user can only
--   ever see / mark-read / delete their OWN rows (RLS).
-- * There is deliberately NO insert policy (and no INSERT
--   grant) for `authenticated`: nobody can write a notification
--   directly, not even for themselves. Rows are created only
--   through the three security-definer RPCs below, which check
--   the caller's role first. Students can never send.
-- * notify_users  : Admin or Teacher -> an explicit list of
--                   profile ids (distinct, caller skipped, ids
--                   that are not real profiles skipped so one
--                   stale id cannot fail the whole batch).
-- * notify_class  : Admin (any class) or the Teacher assigned
--                   to that class -> every student of the class.
-- * notify_school : ADMIN ONLY -> every profile except caller.
--                   Teachers are intentionally not allowed to
--                   blast the whole school; a teacher's event
--                   notifies their assigned classes via
--                   notify_class (once per class). This also
--                   avoids relying on teachers being able to
--                   list every profile id app-side (profiles RLS
--                   only lets them read their own row).
-- * `type` is one of homework / result / fees / event /
--   payment / general. The RPCs coerce an unknown type to
--   'general' instead of failing, so a typo in app code can
--   never lose a notification.
-- * Title/body are trimmed and length-capped in the RPCs.
-- * UPDATE is column-limited to `is_read`, so a user cannot
--   rewrite the title/body of a notification they received.
-- ============================================================

create extension if not exists pgcrypto;

-- ------------------------------------------------------------
-- Table
-- ------------------------------------------------------------
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null
    references public.profiles (id) on delete cascade,
  title text not null default '',
  body text not null default '',
  type text not null default 'general'
    check (type in ('homework', 'result', 'fees', 'event',
                    'payment', 'general')),
  related_id text,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- If an earlier draft of the table already exists, make sure
-- every column is present (no-op on a fresh install).
alter table public.notifications
  add column if not exists title text not null default '';
alter table public.notifications
  add column if not exists body text not null default '';
alter table public.notifications
  add column if not exists type text not null default 'general';
alter table public.notifications
  add column if not exists related_id text;
alter table public.notifications
  add column if not exists is_read boolean not null default false;
alter table public.notifications
  add column if not exists created_at timestamptz not null default now();

create index if not exists notifications_user_unread_created_idx
  on public.notifications (user_id, is_read, created_at desc);

-- ------------------------------------------------------------
-- Row Level Security: own rows only, no direct inserts
-- ------------------------------------------------------------
alter table public.notifications enable row level security;

drop policy if exists "notifications: read own" on public.notifications;
create policy "notifications: read own"
  on public.notifications for select
  to authenticated
  using (user_id = auth.uid());

drop policy if exists "notifications: mark own read"
  on public.notifications;
create policy "notifications: mark own read"
  on public.notifications for update
  to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

drop policy if exists "notifications: delete own"
  on public.notifications;
create policy "notifications: delete own"
  on public.notifications for delete
  to authenticated
  using (user_id = auth.uid());

-- No INSERT policy on purpose (see header). Grants match the
-- policies; UPDATE is limited to the is_read column only.
revoke all on public.notifications from anon;
revoke insert on public.notifications from authenticated;
grant select, delete on public.notifications to authenticated;
grant update (is_read) on public.notifications to authenticated;

-- ------------------------------------------------------------
-- RPC: notify_users — Admin/Teacher -> explicit profile ids
-- Returns how many notification rows were inserted.
-- ------------------------------------------------------------
create or replace function public.notify_users(
  p_user_ids uuid[],
  p_title text,
  p_body text,
  p_type text,
  p_related_id text default null
)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text := public.my_role();
  v_type text := case
    when lower(coalesce(p_type, '')) in
         ('homework', 'result', 'fees', 'event', 'payment', 'general')
      then lower(p_type)
    else 'general'
  end;
  v_count integer := 0;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated' using errcode = '42501';
  end if;
  if v_role not in ('admin', 'teacher') then
    raise exception 'Only admin or teacher can send notifications'
      using errcode = '42501';
  end if;
  if coalesce(btrim(p_title), '') = '' then
    raise exception 'Notification title is required';
  end if;
  if p_user_ids is null or cardinality(p_user_ids) = 0 then
    return 0;
  end if;

  insert into public.notifications
    (user_id, title, body, type, related_id)
  select distinct p.id,
         left(btrim(p_title), 200),
         left(coalesce(btrim(p_body), ''), 1000),
         v_type,
         p_related_id
  from unnest(p_user_ids) as wanted (id)
  join public.profiles p on p.id = wanted.id
  where p.id <> auth.uid();

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- ------------------------------------------------------------
-- RPC: notify_class — Admin (any class) or the class's own
-- Teacher -> every student admitted into that class.
-- Returns how many notification rows were inserted.
-- ------------------------------------------------------------
create or replace function public.notify_class(
  p_class_id uuid,
  p_title text,
  p_body text,
  p_type text,
  p_related_id text default null
)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role text := public.my_role();
  v_type text := case
    when lower(coalesce(p_type, '')) in
         ('homework', 'result', 'fees', 'event', 'payment', 'general')
      then lower(p_type)
    else 'general'
  end;
  v_count integer := 0;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated' using errcode = '42501';
  end if;
  if v_role = 'admin' then
    null; -- Admin may notify any class.
  elsif v_role = 'teacher'
        and public.is_teacher_of_class(p_class_id) then
    null; -- Teacher may notify only their assigned classes.
  else
    raise exception
      'Only admin or the teacher of this class can notify it'
      using errcode = '42501';
  end if;
  if coalesce(btrim(p_title), '') = '' then
    raise exception 'Notification title is required';
  end if;

  insert into public.notifications
    (user_id, title, body, type, related_id)
  select distinct s.profile_id,
         left(btrim(p_title), 200),
         left(coalesce(btrim(p_body), ''), 1000),
         v_type,
         p_related_id
  from public.students s
  where s.class_id = p_class_id
    and s.profile_id <> auth.uid();

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- ------------------------------------------------------------
-- RPC: notify_school — ADMIN ONLY -> every profile (admins,
-- teachers and students) except the caller.
-- Teachers: use notify_class per assigned class instead.
-- Returns how many notification rows were inserted.
-- ------------------------------------------------------------
create or replace function public.notify_school(
  p_title text,
  p_body text,
  p_type text,
  p_related_id text default null
)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_type text := case
    when lower(coalesce(p_type, '')) in
         ('homework', 'result', 'fees', 'event', 'payment', 'general')
      then lower(p_type)
    else 'general'
  end;
  v_count integer := 0;
begin
  if auth.uid() is null then
    raise exception 'Not authenticated' using errcode = '42501';
  end if;
  if not public.is_admin() then
    raise exception 'Only admin can notify the whole school'
      using errcode = '42501';
  end if;
  if coalesce(btrim(p_title), '') = '' then
    raise exception 'Notification title is required';
  end if;

  insert into public.notifications
    (user_id, title, body, type, related_id)
  select p.id,
         left(btrim(p_title), 200),
         left(coalesce(btrim(p_body), ''), 1000),
         v_type,
         p_related_id
  from public.profiles p
  where p.id <> auth.uid();

  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

-- ------------------------------------------------------------
-- Execute grants: signed-in users only (role checks inside
-- each function decide who may actually send).
-- ------------------------------------------------------------
revoke execute on function
  public.notify_users(uuid[], text, text, text, text)
  from public, anon;
revoke execute on function
  public.notify_class(uuid, text, text, text, text)
  from public, anon;
revoke execute on function
  public.notify_school(text, text, text, text)
  from public, anon;

grant execute on function
  public.notify_users(uuid[], text, text, text, text)
  to authenticated;
grant execute on function
  public.notify_class(uuid, text, text, text, text)
  to authenticated;
grant execute on function
  public.notify_school(text, text, text, text)
  to authenticated;

-- Optional (not required by the app today — the bell refreshes
-- on open / pull-to-refresh): enable realtime for live badges.
-- alter publication supabase_realtime add table public.notifications;
