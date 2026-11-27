-- Native control room: database setup
-- Paste all of this into Supabase > SQL Editor > New query, then click Run.
-- It is safe to run again. It never deletes your data.

-- 1. Two tables. Each row holds one client or one job as a JSON document.
create table if not exists public.clients (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

create table if not exists public.tasks (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

-- 2. Stamp every change with the time and the person who made it.
create or replace function public.touch_row()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  new.updated_by = auth.uid();
  return new;
end
$$;

drop trigger if exists touch_clients on public.clients;
create trigger touch_clients before insert or update on public.clients
  for each row execute function public.touch_row();

drop trigger if exists touch_tasks on public.tasks;
create trigger touch_tasks before insert or update on public.tasks
  for each row execute function public.touch_row();

-- 3. Security. Only signed-in team members can read or change anything.
--    Nobody can sign themselves up: you create each login in Authentication > Users.
alter table public.clients enable row level security;
alter table public.tasks enable row level security;

drop policy if exists "Team has full access" on public.clients;
create policy "Team has full access" on public.clients
  for all to authenticated using (true) with check (true);

drop policy if exists "Team has full access" on public.tasks;
create policy "Team has full access" on public.tasks
  for all to authenticated using (true) with check (true);

revoke all on public.clients, public.tasks from anon;
grant select, insert, update, delete on public.clients, public.tasks to authenticated;

-- 4. Merge a few fields into a document without overwriting the rest.
create or replace function public.patch_doc(p_table text, p_id text, p_patch jsonb)
returns void
language plpgsql
security invoker
set search_path = public
as $$
begin
  if p_table = 'clients' then
    update public.clients set data = data || p_patch where id = p_id;
  elsif p_table = 'tasks' then
    update public.tasks set data = data || p_patch where id = p_id;
  else
    raise exception 'Unknown table %', p_table;
  end if;
  if not found then
    raise exception 'Document % not found', p_id;
  end if;
end
$$;

revoke all on function public.patch_doc(text, text, jsonb) from public, anon;
grant execute on function public.patch_doc(text, text, jsonb) to authenticated;

-- 5. Live updates, so everyone sees a job move without refreshing.
do $$
begin
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'clients') then
    alter publication supabase_realtime add table public.clients;
  end if;
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'tasks') then
    alter publication supabase_realtime add table public.tasks;
  end if;
end
$$;

-- 6. A private folder for brand files (PDFs, images, text). 50 MB per file.
insert into storage.buckets (id, name, public, file_size_limit)
values ('brand-files', 'brand-files', false, 52428800)
on conflict (id) do nothing;

drop policy if exists "Team can read brand files" on storage.objects;
create policy "Team can read brand files" on storage.objects
  for select to authenticated using (bucket_id = 'brand-files');

drop policy if exists "Team can upload brand files" on storage.objects;
create policy "Team can upload brand files" on storage.objects
  for insert to authenticated with check (bucket_id = 'brand-files');

drop policy if exists "Team can delete brand files" on storage.objects;
create policy "Team can delete brand files" on storage.objects
  for delete to authenticated using (bucket_id = 'brand-files');

-- Done. You should see "Success. No rows returned".
