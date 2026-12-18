-- =====================================================================
-- 0004 - Read-only SQL views for reporting / BI (Metabase, Looker Studio, SQL editor)
-- These read the JSON documents and expose proper columns.
-- Views run with the owner's rights; they are NOT exposed to the anon role.
-- =====================================================================
create or replace view public.v_members as
select id,
       data->>'name'    as name,  data->>'email' as email, data->>'phone' as phone,
       data->>'gender'  as gender, data->>'age' as age_band, data->>'marital' as marital,
       data->>'area'    as area,  data->>'status' as status,
       to_timestamp(nullif(data->>'joinedAt','')::numeric / 1000) as joined_at,
       (select count(*) from jsonb_each_text(coalesce(data->'groups','{}'::jsonb)) g where g.value = 'active') as active_groups,
       jsonb_array_length(coalesce(data->'kids','[]'::jsonb)) as kids_count,
       data->'concerns' as concerns
from public.members where coalesce(data->>'_deleted','false') <> 'true';

create or replace view public.v_content as
select id, data->>'type' as type, data->>'title' as title, data->>'topic' as topic_id,
       data->>'audience' as audience, data->>'status' as status, data->>'speaker' as speaker,
       to_timestamp(nullif(data->>'publishedAt','')::numeric / 1000) as published_at,
       to_timestamp(nullif(data->>'expiresAt','')::numeric / 1000)   as expires_at
from public.content where coalesce(data->>'_deleted','false') <> 'true';

create or replace view public.v_content_engagement as
select c.id as content_id, c.data->>'title' as title, c.data->>'status' as status,
       count(*) filter (where f.kind = 'view')    as views,
       count(*) filter (where f.kind = 'up')      as thumbs_up,
       count(*) filter (where f.kind = 'down')    as thumbs_down,
       count(*) filter (where f.kind = 'comment') as comments,
       round(100.0 * count(*) filter (where f.kind = 'up')
             / nullif(count(*) filter (where f.kind in ('up','down')), 0)) as helpful_pct
from public.content c
left join public.feedback f on f.content_id = c.id
group by c.id, c.data;

create or replace view public.v_events as
select e.id, e.data->>'title' as title, e.data->>'place' as place, e.group_id,
       to_timestamp(nullif(e.data->>'at','')::numeric / 1000) as starts_at,
       (select count(*) from public.rsvps r where r.event_id = e.id) as rsvps
from public.events e where coalesce(e.data->>'_deleted','false') <> 'true';

create or replace view public.v_business_listings as
select l.id, l.data->>'biz' as business, l.data->>'cat' as category, l.status,
       (l.data->>'paid')::boolean as paid, nullif(l.data->>'fee','')::numeric as fee,
       l.data->>'website' as website, l.member_id,
       to_timestamp(nullif(l.data->>'expiresAt','')::numeric / 1000) as expires_at,
       (select count(*) from public.feedback f where f.kind = 'bizclick' and f.data->>'bizId' = l.id) as website_clicks
from public.listings l where coalesce(l.data->>'_deleted','false') <> 'true';

create or replace view public.v_prayer_wall as
select p.id, p.data->>'cat' as category, p.status, (p.data->>'anon')::boolean as anonymous,
       to_timestamp(nullif(p.data->>'createdAt','')::numeric / 1000) as created_at,
       (select count(*) from public.prayed d where d.prayer_id = p.id) as people_prayed
from public.prayers p;

create or replace view public.v_pastor_inbox as
select r.id, r.data->>'type' as type, r.status, r.member_id,
       to_timestamp(nullif(r.data->>'createdAt','')::numeric / 1000) as created_at,
       to_timestamp(nullif(r.data->>'repliedAt','')::numeric / 1000) as replied_at
from public.requests r;

create or replace view public.v_action_plan as
select id, nullif(data->>'n','')::int as n, data->>'title' as title, status,
       data->>'owner' as owner, data->>'dueAt' as due_at,
       jsonb_array_length(coalesce(data->'tasks','[]'::jsonb)) as tasks_total,
       (select count(*) from jsonb_array_elements(coalesce(data->'tasks','[]'::jsonb)) t where t->>'done' = 'true') as tasks_done
from public.actions order by 2;

revoke all on public.v_members, public.v_content, public.v_content_engagement, public.v_events,
              public.v_business_listings, public.v_prayer_wall, public.v_pastor_inbox, public.v_action_plan
  from anon, authenticated;
