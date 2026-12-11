-- Oxford PM: database set-up for Supabase
-- Paste into Supabase > SQL Editor and press Run. Safe to run more than once.

-- One table holds every record in the app (projects, variations, claim lines and so on).
-- "path" names the record, for example 'projects/ox65' or 'projects/ox65/variations/v1'.
create table if not exists public.docs (
  path        text primary key,
  parent      text not null,              -- the collection it belongs to, e.g. 'projects/ox65/variations'
  data        jsonb not null default '{}'::jsonb,
  updated_at  timestamptz not null default now(),
  updated_by  uuid default auth.uid()
);

create index if not exists docs_parent_idx on public.docs (parent);

-- Keep updated_at and updated_by current on every change
create or replace function public.docs_touch() returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  return new;
end $$;

drop trigger if exists docs_touch on public.docs;
create trigger docs_touch before insert or update on public.docs
  for each row execute function public.docs_touch();

-- Let signed-in users use the table (newer Supabase projects don't grant this by default)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.docs to authenticated;

-- Only signed-in users can read or change anything
alter table public.docs enable row level security;

drop policy if exists "signed in can read"   on public.docs;
drop policy if exists "signed in can insert" on public.docs;
drop policy if exists "signed in can update" on public.docs;
drop policy if exists "signed in can delete" on public.docs;

create policy "signed in can read"   on public.docs for select to authenticated using (true);
create policy "signed in can insert" on public.docs for insert to authenticated with check (true);
create policy "signed in can update" on public.docs for update to authenticated using (true) with check (true);
create policy "signed in can delete" on public.docs for delete to authenticated using (true);

-- Live updates, so everyone sees changes straight away
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;
