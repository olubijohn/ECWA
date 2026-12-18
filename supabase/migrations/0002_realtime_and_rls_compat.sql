-- =====================================================================
-- 0002 - Realtime + Row Level Security in "COMPAT" mode
-- COMPAT mirrors how the app behaved on the Artifact platform: the browser
-- (anon key) can read and write every collection, and the app itself enforces
-- roles. This is fine for a pilot/demo but NOT for real member data.
-- Move to 0005_rls_secure.sql (docs/HARDENING.md) before going live.
-- =====================================================================
do $$
declare
  c text;
  colls text[] := array[
    'staff','roles','members','groups','topics','content','events','rsvps',
    'prayers','prayed','requests','feedback','messages','listings','actions','settings'];
begin
  foreach c in array colls loop
    execute format('alter table public.%I enable row level security', c);
    execute format('drop policy if exists compat_select on public.%I', c);
    execute format('drop policy if exists compat_insert on public.%I', c);
    execute format('drop policy if exists compat_update on public.%I', c);
    execute format('create policy compat_select on public.%I for select to anon, authenticated using (true)', c);
    execute format('create policy compat_insert on public.%I for insert to anon, authenticated with check (true)', c);
    execute format('create policy compat_update on public.%I for update to anon, authenticated using (true) with check (true)', c);
    -- no DELETE policy on purpose: the app soft-deletes ({_deleted:true})
    if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
       and not exists (select 1 from pg_publication_tables
                       where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = c) then
      execute format('alter publication supabase_realtime add table public.%I', c);
    end if;
  end loop;
end $$;
