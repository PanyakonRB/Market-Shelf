-- Research & Market Information: roles and access requests.
-- Run once in Supabase > SQL Editor > New query, after setup.sql. Safe to run again.
--
-- Whoever signs in is added here as 'pending'. An Admin picks their role on the Admin page.
--   pending      asked for access, waiting for an Admin (view only)
--   rejected     an Admin said no (view only)
--   viewer       view only
--   contributor  add and move Board tasks
--   editor       Board + catalog edits and photo uploads on the Admin page
--   admin        everything, and approves people and changes their roles
-- Every email already in the table becomes an Admin.

-- 1. Role and decision columns on the existing editors table.
alter table public.editors add column if not exists role text;
update public.editors set email = lower(email) where email <> lower(email);
update public.editors set role = 'admin' where role is null;
alter table public.editors alter column role set default 'pending';
alter table public.editors alter column role set not null;
alter table public.editors drop constraint if exists editors_role_check;
alter table public.editors add constraint editors_role_check
  check (role in ('pending','rejected','viewer','contributor','editor','admin'));
alter table public.editors add column if not exists requested_at timestamptz not null default now();
alter table public.editors add column if not exists decided_at timestamptz;
alter table public.editors add column if not exists decided_by text;

-- 2. The signed-in person's role. Runs with the owner's rights, so rules can use it without loops.
create or replace function public.my_role() returns text
  language sql stable security definer set search_path = public as $$
  select role from public.editors where email = lower(coalesce(auth.jwt()->>'email', ''))
$$;
revoke all on function public.my_role() from public;
grant execute on function public.my_role() to anon, authenticated, service_role;

-- 3. Saved data: Board needs Contributor or above; catalog edits and share prices need Editor or above.
drop policy if exists "editors can write" on public.docs;
drop policy if exists "contributors write board" on public.docs;
create policy "contributors write board" on public.docs for all to authenticated
  using (collection = 'board' and public.my_role() in ('contributor','editor','admin'))
  with check (collection = 'board' and public.my_role() in ('contributor','editor','admin'));
drop policy if exists "editors write catalog" on public.docs;
create policy "editors write catalog" on public.docs for all to authenticated
  using (collection <> 'board' and public.my_role() in ('editor','admin'))
  with check (collection <> 'board' and public.my_role() in ('editor','admin'));

-- 4. The people list: you see your own row; Admins see and change everyone.
drop policy if exists "see own editor row" on public.editors;
drop policy if exists "see own row, admins see all" on public.editors;
create policy "see own row, admins see all" on public.editors for select to authenticated
  using (email = lower(auth.jwt()->>'email') or public.my_role() = 'admin');
drop policy if exists "ask for access" on public.editors;
create policy "ask for access" on public.editors for insert to authenticated
  with check (email = lower(auth.jwt()->>'email') and role = 'pending' and decided_at is null and decided_by is null);
drop policy if exists "admins add people" on public.editors;
create policy "admins add people" on public.editors for insert to authenticated
  with check (public.my_role() = 'admin');
drop policy if exists "admins change roles" on public.editors;
create policy "admins change roles" on public.editors for update to authenticated
  using (public.my_role() = 'admin') with check (public.my_role() = 'admin');
drop policy if exists "admins remove people" on public.editors;
create policy "admins remove people" on public.editors for delete to authenticated
  using (public.my_role() = 'admin');

-- 5. Never leave the site without an Admin.
create or replace function public.keep_one_admin() returns trigger
  language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.editors where role = 'admin') then
    raise exception 'At least one Admin must remain';
  end if;
  return null;
end $$;
drop trigger if exists keep_one_admin on public.editors;
create trigger keep_one_admin after update or delete on public.editors
  for each statement execute function public.keep_one_admin();

-- 6. Photo uploads need Editor or above.
drop policy if exists "editors can upload photos" on storage.objects;
create policy "editors can upload photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and public.my_role() in ('editor','admin'));

-- 7. Table rights (the rules above still decide who may do what).
grant select, insert, update, delete on public.editors to authenticated;
grant usage on schema public to service_role;
grant all on public.docs, public.editors to service_role;
