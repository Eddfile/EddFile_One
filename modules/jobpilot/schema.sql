-- JobPilot România — schemă inițială Supabase / PostgreSQL
-- Rulează numai într-un proiect Supabase nou, după ce ai înțeles că acest SQL creează tabele și politici.
-- Nu conține date de test și nu creează autentificarea; Supabase Auth gestionează conturile.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  business_name text not null default '',
  phone text not null default '',
  service_category text not null default 'Alte servicii',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  phone text not null,
  email text,
  address text,
  notes text,
  created_at timestamptz not null default now(),
  unique (id, owner_id)
);

create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid,
  title text not null,
  description text,
  service_category text not null default 'Alte servicii',
  status text not null default 'planificata'
    check (status in ('planificata','in_lucru','finalizata','anulata')),
  scheduled_at timestamptz,
  address text,
  estimated_amount numeric(12,2) not null default 0 check (estimated_amount >= 0),
  final_amount numeric(12,2) check (final_amount is null or final_amount >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, owner_id),
  constraint jobs_client_same_owner
    foreign key (client_id, owner_id) references public.clients(id, owner_id) on delete set null (client_id)
);

create table if not exists public.quotes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid not null,
  job_id uuid,
  quote_number text not null,
  status text not null default 'draft'
    check (status in ('draft','sent','accepted','rejected','expired')),
  currency text not null default 'RON' check (currency = 'RON'),
  notes text,
  valid_until date,
  subtotal numeric(12,2) not null default 0 check (subtotal >= 0),
  tax_amount numeric(12,2) not null default 0 check (tax_amount >= 0),
  total numeric(12,2) not null default 0 check (total >= 0),
  created_at timestamptz not null default now(),
  unique (id, owner_id),
  unique (owner_id, quote_number),
  constraint quotes_client_same_owner
    foreign key (client_id, owner_id) references public.clients(id, owner_id) on delete cascade,
  constraint quotes_job_same_owner
    foreign key (job_id, owner_id) references public.jobs(id, owner_id) on delete set null (job_id)
);

create table if not exists public.quote_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  quote_id uuid not null,
  description text not null,
  quantity numeric(12,2) not null default 1 check (quantity > 0),
  unit text not null default 'buc.',
  unit_price numeric(12,2) not null default 0 check (unit_price >= 0),
  line_total numeric(12,2) not null default 0 check (line_total >= 0),
  created_at timestamptz not null default now(),
  constraint quote_items_quote_same_owner
    foreign key (quote_id, owner_id) references public.quotes(id, owner_id) on delete cascade
);

create table if not exists public.job_photos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  job_id uuid not null,
  storage_path text not null,
  photo_type text not null default 'other' check (photo_type in ('before','after','other')),
  caption text,
  created_at timestamptz not null default now(),
  constraint job_photos_job_same_owner
    foreign key (job_id, owner_id) references public.jobs(id, owner_id) on delete cascade
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  client_id uuid,
  job_id uuid,
  title text not null,
  due_at timestamptz not null,
  status text not null default 'open' check (status in ('open','done','cancelled')),
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint reminders_client_same_owner
    foreign key (client_id, owner_id) references public.clients(id, owner_id) on delete set null (client_id),
  constraint reminders_job_same_owner
    foreign key (job_id, owner_id) references public.jobs(id, owner_id) on delete set null (job_id)
);

create index if not exists clients_owner_name_idx on public.clients(owner_id, name);
create index if not exists jobs_owner_date_idx on public.jobs(owner_id, scheduled_at);
create index if not exists jobs_owner_status_idx on public.jobs(owner_id, status);
create index if not exists quotes_owner_created_idx on public.quotes(owner_id, created_at desc);
create index if not exists reminders_owner_due_idx on public.reminders(owner_id, due_at) where status = 'open';

-- Permisiuni explicite: nu acordăm acces anon. RLS decide ce rânduri sunt accesibile.
revoke all on public.profiles, public.clients, public.jobs, public.quotes,
  public.quote_items, public.job_photos, public.reminders from anon, authenticated;
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.clients, public.jobs, public.quotes,
  public.quote_items, public.job_photos, public.reminders to authenticated;

-- Izolare per utilizator: utilizatorul autentificat vede/modifică doar propriile date.
alter table public.profiles enable row level security;
alter table public.clients enable row level security;
alter table public.jobs enable row level security;
alter table public.quotes enable row level security;
alter table public.quote_items enable row level security;
alter table public.job_photos enable row level security;
alter table public.reminders enable row level security;

create policy "profiles_select_own" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "profiles_insert_own" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
create policy "profiles_update_own" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy "clients_select_own" on public.clients for select to authenticated using (owner_id = (select auth.uid()));
create policy "clients_insert_own" on public.clients for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "clients_update_own" on public.clients for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "clients_delete_own" on public.clients for delete to authenticated using (owner_id = (select auth.uid()));

create policy "jobs_select_own" on public.jobs for select to authenticated using (owner_id = (select auth.uid()));
create policy "jobs_insert_own" on public.jobs for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "jobs_update_own" on public.jobs for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "jobs_delete_own" on public.jobs for delete to authenticated using (owner_id = (select auth.uid()));

create policy "quotes_select_own" on public.quotes for select to authenticated using (owner_id = (select auth.uid()));
create policy "quotes_insert_own" on public.quotes for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "quotes_update_own" on public.quotes for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "quotes_delete_own" on public.quotes for delete to authenticated using (owner_id = (select auth.uid()));

create policy "quote_items_select_own" on public.quote_items for select to authenticated using (owner_id = (select auth.uid()));
create policy "quote_items_insert_own" on public.quote_items for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "quote_items_update_own" on public.quote_items for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "quote_items_delete_own" on public.quote_items for delete to authenticated using (owner_id = (select auth.uid()));

create policy "job_photos_select_own" on public.job_photos for select to authenticated using (owner_id = (select auth.uid()));
create policy "job_photos_insert_own" on public.job_photos for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "job_photos_update_own" on public.job_photos for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "job_photos_delete_own" on public.job_photos for delete to authenticated using (owner_id = (select auth.uid()));

create policy "reminders_select_own" on public.reminders for select to authenticated using (owner_id = (select auth.uid()));
create policy "reminders_insert_own" on public.reminders for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "reminders_update_own" on public.reminders for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "reminders_delete_own" on public.reminders for delete to authenticated using (owner_id = (select auth.uid()));

-- Bucket privat pentru fotografii. Fișierele trebuie salvate în folderul cu UUID-ul proprietarului.
insert into storage.buckets (id, name, public)
values ('job-photos', 'job-photos', false)
on conflict (id) do update set public = false;

create policy "job_photos_storage_select_own" on storage.objects
for select to authenticated
using (bucket_id = 'job-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "job_photos_storage_insert_own" on storage.objects
for insert to authenticated
with check (bucket_id = 'job-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "job_photos_storage_update_own" on storage.objects
for update to authenticated
using (bucket_id = 'job-photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
with check (bucket_id = 'job-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy "job_photos_storage_delete_own" on storage.objects
for delete to authenticated
using (bucket_id = 'job-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- La înscriere, aplicația trebuie să creeze și rândul corespondent din public.profiles
-- cu id egal cu UUID-ul primit de la Supabase Auth.
-- Scriptul este destinat unei baze noi; politicile create nu sunt idempotente.
