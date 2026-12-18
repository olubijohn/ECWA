-- =====================================================================
-- 0003 - Storage bucket for uploaded images (hero, group, content, logo)
-- Public read (images are shown to anyone), 5 MB cap, images only.
-- =====================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('church-assets', 'church-assets', true, 5242880,
        array['image/png','image/jpeg','image/webp','image/gif','image/svg+xml'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "church-assets public read"   on storage.objects;
drop policy if exists "church-assets compat upload" on storage.objects;
create policy "church-assets public read"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'church-assets');
-- COMPAT: anyone with the anon key can upload. Replaced in 0005 by staff-only upload.
create policy "church-assets compat upload"
  on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'church-assets');
