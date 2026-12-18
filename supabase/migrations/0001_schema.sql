-- =====================================================================
-- ECWA Gospel Church portal - 0001_schema.sql
-- Creates one table per app collection. Each row is a JSONB document:
--   id text PRIMARY KEY, data jsonb, created_at, updated_at
-- plus generated, indexed columns for the fields the app filters on.
-- Safe to re-run (idempotent).
-- =====================================================================

create or replace function public.ecwa_touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

do $$
declare
  c text;
  colls text[] := array[
    'staff','roles','members','groups','topics','content','events','rsvps',
    'prayers','prayed','requests','feedback','messages','listings','actions','settings'];
begin
  foreach c in array colls loop
    execute format($f$
      create table if not exists public.%I (
        id         text primary key,
        data       jsonb not null default '{}'::jsonb,
        created_at timestamptz not null default now(),
        updated_at timestamptz not null default now(),
        constraint %I check (jsonb_typeof(data) = 'object')
      )$f$, c, c || '_data_is_object');
    execute format('drop trigger if exists trg_touch on public.%I', c);
    execute format('create trigger trg_touch before update on public.%I
                    for each row execute function public.ecwa_touch_updated_at()', c);
  end loop;
end $$;

-- ---------- generated columns (text only, so bad data can never break an insert) ----------
alter table public.members  add column if not exists email      text generated always as (lower(data->>'email')) stored;
alter table public.members  add column if not exists status     text generated always as (data->>'status') stored;
alter table public.staff    add column if not exists email      text generated always as (lower(data->>'email')) stored;
alter table public.staff    add column if not exists status     text generated always as (data->>'status') stored;
alter table public.staff    add column if not exists role_id    text generated always as (data->>'roleId') stored;
alter table public.content  add column if not exists status     text generated always as (data->>'status') stored;
alter table public.content  add column if not exists type       text generated always as (data->>'type') stored;
alter table public.content  add column if not exists topic_id   text generated always as (data->>'topic') stored;
alter table public.events   add column if not exists group_id   text generated always as (data->>'groupId') stored;
alter table public.rsvps    add column if not exists event_id   text generated always as (data->>'eventId') stored;
alter table public.rsvps    add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.prayers  add column if not exists status     text generated always as (data->>'status') stored;
alter table public.prayers  add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.prayed   add column if not exists prayer_id  text generated always as (data->>'prayerId') stored;
alter table public.prayed   add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.requests add column if not exists status     text generated always as (data->>'status') stored;
alter table public.requests add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.feedback add column if not exists kind       text generated always as (data->>'kind') stored;
alter table public.feedback add column if not exists content_id text generated always as (data->>'contentId') stored;
alter table public.feedback add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.messages add column if not exists group_id   text generated always as (data->>'groupId') stored;
alter table public.messages add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.listings add column if not exists status     text generated always as (data->>'status') stored;
alter table public.listings add column if not exists member_id  text generated always as (data->>'memberId') stored;
alter table public.actions  add column if not exists status     text generated always as (data->>'status') stored;

-- ---------- indexes ----------
create index if not exists members_email_idx     on public.members (email);
create index if not exists members_status_idx    on public.members (status);
create unique index if not exists staff_email_uq on public.staff (email) where email is not null;
create index if not exists content_status_idx    on public.content (status, type);
create index if not exists content_topic_idx     on public.content (topic_id);
create index if not exists events_group_idx      on public.events (group_id);
create index if not exists rsvps_event_idx       on public.rsvps (event_id);
create index if not exists prayers_status_idx    on public.prayers (status);
create index if not exists prayed_prayer_idx     on public.prayed (prayer_id);
create index if not exists requests_member_idx   on public.requests (member_id, status);
create index if not exists feedback_content_idx  on public.feedback (content_id, kind);
create index if not exists feedback_member_idx   on public.feedback (member_id);
create index if not exists messages_group_idx    on public.messages (group_id);
create index if not exists listings_status_idx   on public.listings (status);
create index if not exists actions_status_idx    on public.actions (status);
-- full-text search helper (optional, for future server-side search)
create index if not exists content_search_idx    on public.content using gin ((to_tsvector('simple', coalesce(data->>'title','') || ' ' || coalesce(data->>'hook','') )));

comment on table public.members  is 'Church members (profile, groups, family links, kids) - JSON doc per member';
comment on table public.staff    is 'Admin users. data.passHash = sha256(lower(email)||":"||passcode). See docs/HARDENING.md';
comment on table public.settings is 'Single row id=main: fees, categories, landing images, logo, follow-up date';
