-- Market Shelf: let part-time market checkers send their work from check/ (the ตรวจตลาด page).
-- Run once in Supabase > SQL Editor > New query, after setup.sql, roles.sql and private.sql. Safe to run again.
-- If private.sql is ever run again, run this file again afterwards (both set the "anyone can read" rule).
--
-- Who can do what with the 'fieldcheck' collection (one record per checker per day):
--   * anyone who signs in with email (even 'pending') can send and update their OWN record and upload its photos
--   * people marked 'rejected' cannot
--   * only the checker, Editors and Admins can read the records (the public site never shows them)
-- Photos go to the existing 'photos' bucket under fieldcheck/. That bucket is public, so a photo can be
-- opened by anyone who has its exact link; the links are long and not listed anywhere public.

-- 1. Reading: everything as before, except 'private' (Editors/Admins) and 'fieldcheck' (owner + Editors/Admins).
drop policy if exists "anyone can read" on public.docs;
create policy "anyone can read" on public.docs for select
  using (
    collection not in ('private','fieldcheck','staff')
    or (collection in ('private','fieldcheck') and public.my_role() in ('editor','admin'))
    or (collection = 'staff' and public.my_role() = 'admin')
    or (collection in ('fieldcheck','staff') and data->>'by' = lower(coalesce(auth.jwt()->>'email','')))
  );
-- (same rule as staff.sql, so running either file last keeps the hiring papers closed)

-- 2. Writing: a checker writes only the records that carry their own email.
drop policy if exists "checkers write own field checks" on public.docs;
create policy "checkers write own field checks" on public.docs for all to authenticated
  using (collection = 'fieldcheck' and data->>'by' = lower(auth.jwt()->>'email')
         and coalesce(public.my_role(),'pending') <> 'rejected')
  with check (collection = 'fieldcheck' and data->>'by' = lower(auth.jwt()->>'email')
         and coalesce(public.my_role(),'pending') <> 'rejected');

-- 3. Photos: signed-in checkers may add files under fieldcheck/ (they cannot replace or delete anything).
drop policy if exists "checkers upload field photos" on storage.objects;
create policy "checkers upload field photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and name like 'fieldcheck/%'
              and coalesce(public.my_role(),'pending') <> 'rejected');
