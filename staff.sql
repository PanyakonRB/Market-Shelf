-- Market Shelf: hiring papers from check/join.html (application, bank account, ID card copy, NDA, signature).
-- Run once in Supabase > SQL Editor > New query, after setup.sql, roles.sql, private.sql and fieldcheck.sql. Safe to run again.
-- If private.sql or fieldcheck.sql is ever run again, run this file again afterwards.
--
-- These records hold ID numbers and bank accounts, so:
--   * the 'staff' collection: the applicant reads/writes only their own record; only Admins read everyone's
--     (Editors do NOT see it)
--   * files go to a PRIVATE bucket 'staff-docs' under <their email>/ ; only the applicant and Admins can open them,
--     and only through short-lived links

-- 1. Private bucket.
insert into storage.buckets (id, name, public) values ('staff-docs', 'staff-docs', false)
  on conflict (id) do update set public = false;

-- 2. Reading saved records (replaces the rule from private.sql / fieldcheck.sql with one that covers all three).
drop policy if exists "anyone can read" on public.docs;
create policy "anyone can read" on public.docs for select
  using (
    collection not in ('private','fieldcheck','staff')
    or (collection in ('private','fieldcheck') and public.my_role() in ('editor','admin'))
    or (collection = 'staff' and public.my_role() = 'admin')
    or (collection in ('fieldcheck','staff') and data->>'by' = lower(coalesce(auth.jwt()->>'email','')))
  );

-- 3. Editors keep editing the catalog, but their write rule must not reach the staff papers.
drop policy if exists "editors write catalog" on public.docs;
create policy "editors write catalog" on public.docs for all to authenticated
  using (collection not in ('board','staff') and public.my_role() in ('editor','admin'))
  with check (collection not in ('board','staff') and public.my_role() in ('editor','admin'));

-- 4. Applicants send and update their own papers.
drop policy if exists "applicants write own papers" on public.docs;
create policy "applicants write own papers" on public.docs for all to authenticated
  using (collection = 'staff' and data->>'by' = lower(auth.jwt()->>'email')
         and coalesce(public.my_role(),'pending') <> 'rejected')
  with check (collection = 'staff' and data->>'by' = lower(auth.jwt()->>'email')
         and coalesce(public.my_role(),'pending') <> 'rejected');

-- 5. Files in the private bucket.
drop policy if exists "applicants upload own papers" on storage.objects;
create policy "applicants upload own papers" on storage.objects for insert to authenticated
  with check (bucket_id = 'staff-docs' and (storage.foldername(name))[1] = lower(auth.jwt()->>'email')
              and coalesce(public.my_role(),'pending') <> 'rejected');
drop policy if exists "applicants and admins open papers" on storage.objects;
create policy "applicants and admins open papers" on storage.objects for select to authenticated
  using (bucket_id = 'staff-docs' and ((storage.foldername(name))[1] = lower(auth.jwt()->>'email') or public.my_role() = 'admin'));
drop policy if exists "admins remove papers" on storage.objects;
create policy "admins remove papers" on storage.objects for delete to authenticated
  using (bucket_id = 'staff-docs' and public.my_role() = 'admin');
