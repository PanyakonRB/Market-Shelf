-- Research & Market Information: lock the Event survey results page to Editors and Admins.
-- Run once in Supabase > SQL Editor > New query, after setup.sql and roles.sql. Safe to run again.
-- If setup.sql is ever run again, run this file again afterwards.
--
-- Saved records in the 'private' collection (the event survey summary) can only be read by
-- people whose role is Editor or Admin. Everything else stays readable by anyone, as before.

drop policy if exists "anyone can read" on public.docs;
create policy "anyone can read" on public.docs for select
  using (collection <> 'private' or public.my_role() in ('editor','admin'));
