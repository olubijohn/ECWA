-- =====================================================================
-- 0005 - SECURE Row Level Security (Phase 2)  -- run ONLY after you have
-- wired Supabase Auth into the app (docs/HARDENING.md, steps 1-4).
-- It REPLACES the open "compat" policies from 0002/0003.
-- After this runs, anonymous visitors can only read public things and the
-- sign-in/sign-up code must use Supabase Auth.  Safe to re-run.
-- =====================================================================

-- ---------- link rows to auth users ----------
alter table public.members add column if not exists auth_uid text generated always as (data->>'authUid') stored;
alter table public.staff   add column if not exists auth_uid text generated always as (data->>'authUid') stored;
create unique index if not exists members_auth_uid_uq on public.members (auth_uid) where auth_uid is not null;
create unique index if not exists staff_auth_uid_uq   on public.staff   (auth_uid) where auth_uid is not null;

-- ---------- helper functions (SECURITY DEFINER so policies can read staff/members) ----------
create or replace function public.ecwa_is_staff() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.staff s
                 where s.auth_uid = auth.uid()::text and s.status = 'active')
$$;

create or replace function public.ecwa_has_perm(p text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.staff s
                 where s.auth_uid = auth.uid()::text and s.status = 'active'
                   and coalesce(s.data->'perms', '[]'::jsonb) ? p)
$$;

create or replace function public.ecwa_has_any(p text[]) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.staff s
                 where s.auth_uid = auth.uid()::text and s.status = 'active'
                   and coalesce(s.data->'perms', '[]'::jsonb) ?| p)
$$;

create or replace function public.ecwa_member_id() returns text
language sql stable security definer set search_path = public as $$
  select id from public.members where auth_uid = auth.uid()::text limit 1
$$;

-- numbers for the public landing page (no personal data)
create or replace function public.ecwa_public_stats() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'members',  (select count(*) from public.members where status = 'active'),
    'groups',   (select count(*) from public.groups  where coalesce(data->>'_deleted','false') <> 'true'),
    'talks',    (select count(*) from public.content where status = 'published' and type = 'teaching'),
    'prayed',   (select count(*) from public.prayed))
$$;
grant execute on function public.ecwa_public_stats() to anon, authenticated;
grant execute on function public.ecwa_is_staff(), public.ecwa_has_perm(text),
                         public.ecwa_has_any(text[]), public.ecwa_member_id() to anon, authenticated;

-- ---------- guard: what a signed-in (non-manager) member may change in member docs ----------
create or replace function public.ecwa_guard_member_update() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then return new; end if;           -- SQL editor / service role / migrations
  if public.ecwa_has_perm('members.manage') then return new; end if;
  if new.data->>'authUid' is distinct from old.data->>'authUid' then
    -- a person may CLAIM their own pre-existing record once, if the verified login email matches it
    if old.auth_uid is null
       and new.data->>'authUid' = auth.uid()::text
       and lower(coalesce(auth.jwt()->>'email','')) = lower(coalesce(old.data->>'email',''))
       and (new.data - 'authUid') is not distinct from (old.data - 'authUid') then
      return new;
    end if;
    raise exception 'authUid cannot be changed';
  end if;
  if new.data->>'status' is distinct from old.data->>'status' then
    raise exception 'status can only be changed by staff';
  end if;
  if old.auth_uid is distinct from auth.uid()::text then
    -- editing someone else's document: only the family-link map may change
    if (new.data - 'family') is distinct from (old.data - 'family') then
      raise exception 'you may only change family links on another member';
    end if;
  end if;
  return new;
end $$;
drop trigger if exists trg_guard_member on public.members;
create trigger trg_guard_member before update on public.members
  for each row execute function public.ecwa_guard_member_update();

-- ---------- wipe the compat policies ----------
do $$
declare c text; pol record;
begin
  foreach c in array array['staff','roles','members','groups','topics','content','events','rsvps',
    'prayers','prayed','requests','feedback','messages','listings','actions','settings'] loop
    for pol in select policyname from pg_policies where schemaname='public' and tablename=c loop
      execute format('drop policy %I on public.%I', pol.policyname, c);
    end loop;
  end loop;
end $$;

-- ---------- settings, topics, groups, events: public read, permission-gated write ----------
create policy settings_read   on public.settings for select to anon, authenticated using (true);
create policy settings_write  on public.settings for insert to authenticated with check (public.ecwa_has_any(array['setup.manage','plan.edit']));
create policy settings_update on public.settings for update to authenticated using (public.ecwa_has_any(array['setup.manage','plan.edit'])) with check (public.ecwa_has_any(array['setup.manage','plan.edit']));

create policy topics_read   on public.topics for select to anon, authenticated using (true);
create policy topics_write  on public.topics for insert to authenticated with check (public.ecwa_has_perm('topics.manage'));
create policy topics_update on public.topics for update to authenticated using (public.ecwa_has_perm('topics.manage')) with check (public.ecwa_has_perm('topics.manage'));

create policy groups_read   on public.groups for select to anon, authenticated using (true);
create policy groups_write  on public.groups for insert to authenticated with check (public.ecwa_has_perm('groups.manage'));
create policy groups_update on public.groups for update to authenticated using (public.ecwa_has_perm('groups.manage')) with check (public.ecwa_has_perm('groups.manage'));

create policy events_read   on public.events for select to anon, authenticated using (true);
create policy events_write  on public.events for insert to authenticated with check (public.ecwa_has_perm('events.manage'));
create policy events_update on public.events for update to authenticated using (public.ecwa_has_perm('events.manage')) with check (public.ecwa_has_perm('events.manage'));

-- ---------- staff + roles ----------
create policy staff_read   on public.staff for select to authenticated using (public.ecwa_is_staff() or auth_uid = auth.uid()::text);
create policy staff_write  on public.staff for insert to authenticated with check (public.ecwa_has_perm('users.manage'));
create policy staff_update on public.staff for update to authenticated using (public.ecwa_has_perm('users.manage')) with check (public.ecwa_has_perm('users.manage'));
create policy roles_read   on public.roles for select to authenticated using (public.ecwa_is_staff());
create policy roles_write  on public.roles for insert to authenticated with check (public.ecwa_has_perm('users.manage'));
create policy roles_update on public.roles for update to authenticated using (public.ecwa_has_perm('users.manage')) with check (public.ecwa_has_perm('users.manage'));

-- ---------- members (signed-in people can see the directory; see HARDENING.md for the public-profile upgrade) ----------
create policy members_read   on public.members for select to authenticated using (true);
create policy members_insert on public.members for insert to authenticated
  with check (auth_uid = auth.uid()::text or public.ecwa_has_perm('members.manage'));
create policy members_update on public.members for update to authenticated using (true) with check (true); -- trigger above restricts fields

-- ---------- content ----------
create policy content_read_public on public.content for select to anon
  using (status = 'published' and coalesce(data->>'audience','all') = 'all');
create policy content_read_auth on public.content for select to authenticated
  using (status = 'published' or public.ecwa_is_staff());
create policy content_write on public.content for insert to authenticated
  with check (public.ecwa_has_any(array['content.write','content.submit','content.publish','content.approve','content.unpublish']));
create policy content_update on public.content for update to authenticated
  using (public.ecwa_has_any(array['content.write','content.submit','content.publish','content.approve','content.unpublish']))
  with check (public.ecwa_has_any(array['content.write','content.submit','content.publish','content.approve','content.unpublish']));

-- ---------- feedback (views, thumbs, comments, business clicks) ----------
create policy feedback_read_public on public.feedback for select to anon using (kind in ('view','up','down','comment'));
create policy feedback_read_auth   on public.feedback for select to authenticated using (kind <> 'bizclick' or public.ecwa_has_perm('business.manage'));
create policy feedback_insert_anon on public.feedback for insert to anon with check (kind in ('view','bizclick') and member_id is null);
create policy feedback_insert_auth on public.feedback for insert to authenticated
  with check (member_id is null or member_id = public.ecwa_member_id() or public.ecwa_is_staff());
create policy feedback_update      on public.feedback for update to authenticated
  using (member_id = public.ecwa_member_id() or public.ecwa_has_perm('inbox.moderate'))
  with check (member_id = public.ecwa_member_id() or public.ecwa_has_perm('inbox.moderate'));

-- ---------- RSVPs, "I prayed", group chat ----------
create policy rsvps_read    on public.rsvps  for select to authenticated using (true);
create policy rsvps_insert  on public.rsvps  for insert to authenticated with check (member_id = public.ecwa_member_id());
create policy rsvps_update  on public.rsvps  for update to authenticated using (member_id = public.ecwa_member_id()) with check (member_id = public.ecwa_member_id());
create policy prayed_read   on public.prayed for select to anon, authenticated using (true);
create policy prayed_insert on public.prayed for insert to authenticated with check (member_id = public.ecwa_member_id());
create policy prayed_update on public.prayed for update to authenticated using (member_id = public.ecwa_member_id()) with check (member_id = public.ecwa_member_id());
create policy messages_read   on public.messages for select to authenticated using (true);
create policy messages_insert on public.messages for insert to authenticated with check (member_id = public.ecwa_member_id() or public.ecwa_is_staff());
create policy messages_update on public.messages for update to authenticated using (public.ecwa_has_perm('inbox.moderate')) with check (public.ecwa_has_perm('inbox.moderate'));

-- ---------- prayer wall ----------
create policy prayers_read_public on public.prayers for select to anon using (status in ('open','answered'));
create policy prayers_read_auth   on public.prayers for select to authenticated using (true);
create policy prayers_insert on public.prayers for insert to authenticated with check (member_id = public.ecwa_member_id() or public.ecwa_is_staff());
create policy prayers_update on public.prayers for update to authenticated
  using (member_id = public.ecwa_member_id() or public.ecwa_has_perm('inbox.moderate'))
  with check (member_id = public.ecwa_member_id() or public.ecwa_has_perm('inbox.moderate'));

-- ---------- private notes to the pastor ----------
create policy requests_read   on public.requests for select to authenticated
  using (member_id = public.ecwa_member_id() or public.ecwa_has_any(array['inbox.reply','inbox.moderate']));
create policy requests_insert on public.requests for insert to authenticated with check (member_id = public.ecwa_member_id());
create policy requests_update on public.requests for update to authenticated
  using (member_id = public.ecwa_member_id() or public.ecwa_has_any(array['inbox.reply','inbox.moderate']))
  with check (member_id = public.ecwa_member_id() or public.ecwa_has_any(array['inbox.reply','inbox.moderate']));

-- ---------- business listings ----------
create policy listings_read_public on public.listings for select to anon using (status = 'approved');
create policy listings_read_auth   on public.listings for select to authenticated
  using (status = 'approved' or member_id = public.ecwa_member_id() or public.ecwa_has_perm('business.manage'));
create policy listings_insert on public.listings for insert to authenticated with check (member_id = public.ecwa_member_id() or public.ecwa_has_perm('business.manage'));
create policy listings_update on public.listings for update to authenticated
  using (member_id = public.ecwa_member_id() or public.ecwa_has_perm('business.manage'))
  with check (member_id = public.ecwa_member_id() or public.ecwa_has_perm('business.manage'));

-- ---------- action plan (staff only) ----------
create policy actions_read   on public.actions for select to authenticated using (public.ecwa_is_staff());
create policy actions_insert on public.actions for insert to authenticated with check (public.ecwa_has_perm('plan.edit'));
create policy actions_update on public.actions for update to authenticated using (public.ecwa_has_perm('plan.edit')) with check (public.ecwa_has_perm('plan.edit'));

-- ---------- storage: staff-only uploads ----------
drop policy if exists "church-assets compat upload" on storage.objects;
drop policy if exists "church-assets staff upload"  on storage.objects;
drop policy if exists "church-assets staff manage"  on storage.objects;
create policy "church-assets staff upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'church-assets' and public.ecwa_is_staff());
create policy "church-assets staff manage" on storage.objects for update to authenticated
  using (bucket_id = 'church-assets' and public.ecwa_is_staff());
