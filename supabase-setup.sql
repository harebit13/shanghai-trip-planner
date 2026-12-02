-- Shared trip plan storage for shanghai-trip-planner.
-- Anyone who can access the public site can read and edit this single shared plan.
-- Do not store passwords or sensitive personal information here.

create table if not exists public.shanghai_trip_state (
  id text primary key check (id = 'main'),
  state jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.shanghai_trip_state enable row level security;

drop policy if exists "Public can read shared Shanghai trip" on public.shanghai_trip_state;
create policy "Public can read shared Shanghai trip"
  on public.shanghai_trip_state
  for select
  to anon, authenticated
  using (id = 'main');

drop policy if exists "Public can create shared Shanghai trip" on public.shanghai_trip_state;
create policy "Public can create shared Shanghai trip"
  on public.shanghai_trip_state
  for insert
  to anon, authenticated
  with check (id = 'main');

drop policy if exists "Public can update shared Shanghai trip" on public.shanghai_trip_state;
create policy "Public can update shared Shanghai trip"
  on public.shanghai_trip_state
  for update
  to anon, authenticated
  using (id = 'main')
  with check (id = 'main');

grant select, insert, update on public.shanghai_trip_state to anon, authenticated;

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'shanghai_trip_state'
  ) then
    alter publication supabase_realtime add table public.shanghai_trip_state;
  end if;
end
$$;
