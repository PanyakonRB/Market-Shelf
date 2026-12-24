-- Research & Market Information: lock the survey pages (Event survey results, Target insights) to Editors and Admins.
-- Run in Supabase > SQL Editor > New query, after setup.sql and roles.sql. Safe to run again.
-- If setup.sql is ever run again, run this file again afterwards.
--
-- Saved records in the 'private' collection can only be read by people whose role is Editor or Admin.
-- The same rule keeps the field checks and hiring papers closed, so it does not matter which of
-- private.sql, fieldcheck.sql and staff.sql was run last. Everything else stays readable by anyone, as before.

drop policy if exists "anyone can read" on public.docs;
create policy "anyone can read" on public.docs for select
  using (
    collection not in ('private','fieldcheck','staff')
    or (collection in ('private','fieldcheck') and public.my_role() in ('editor','admin'))
    or (collection = 'staff' and public.my_role() = 'admin')
    or (collection in ('fieldcheck','staff') and data->>'by' = lower(coalesce(auth.jwt()->>'email','')))
  );

-- setup.sql's first write rule let anyone with an account write. roles.sql replaced it; this removes it if setup.sql was run again since.
drop policy if exists "editors can write" on public.docs;
