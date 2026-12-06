-- Roottoo Innovation HRMS: run once in Supabase > SQL Editor
create table if not exists companies (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz default now()
);
create table if not exists employees (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  name text not null,
  email text,
  department text,
  job_title text,
  join_date date default current_date,
  status text default 'Active',
  created_at timestamptz default now()
);
create table if not exists leaves (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  employee_id uuid not null references employees(id) on delete cascade,
  leave_type text default 'Casual',
  from_date date not null,
  to_date date not null,
  reason text,
  status text default 'Pending',
  created_at timestamptz default now()
);
create table if not exists attendance (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references companies(id) on delete cascade,
  employee_id uuid not null references employees(id) on delete cascade,
  work_date date not null default current_date,
  check_in timestamptz,
  check_out timestamptz,
  unique (employee_id, work_date)
);

alter table companies enable row level security;
alter table employees enable row level security;
alter table leaves enable row level security;
alter table attendance enable row level security;

create policy "own companies" on companies for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());

create policy "own employees" on employees for all
  using (exists (select 1 from companies c where c.id = company_id and c.owner_id = auth.uid()))
  with check (exists (select 1 from companies c where c.id = company_id and c.owner_id = auth.uid()));

create policy "own leaves" on leaves for all
  using (exists (select 1 from companies c where c.id = company_id and c.owner_id = auth.uid()))
  with check (exists (select 1 from companies c where c.id = company_id and c.owner_id = auth.uid()));

create policy "own attendance" on attendance for all
  using (exists (select 1 from companies c where c.id = company_id and c.owner_id = auth.uid()))
  with check (exists (select 1 from companies c where c.id = company_id and c.owner_id = auth.uid()));
