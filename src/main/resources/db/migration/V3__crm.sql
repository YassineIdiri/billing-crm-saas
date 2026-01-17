-- V3__crm.sql
create extension if not exists pgcrypto;

create table client (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,

  name varchar(200) not null,
  email varchar(255),
  phone varchar(50),
  website varchar(255),

  billing_email varchar(255),
  vat_number varchar(64),

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_client_org_id on client(organization_id);
create index idx_client_org_name on client(organization_id, name);

create table contact (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  client_id uuid not null references client(id) on delete cascade,

  first_name varchar(120),
  last_name varchar(120),
  email varchar(255),
  phone varchar(50),
  job_title varchar(120),

  created_at timestamptz not null default now()
);

create index idx_contact_org_id on contact(organization_id);
create index idx_contact_client_id on contact(client_id);

create table address (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  client_id uuid not null references client(id) on delete cascade,

  label varchar(80),
  line1 varchar(255) not null,
  line2 varchar(255),
  postal_code varchar(32),
  city varchar(120),
  region varchar(120),
  country varchar(2) not null default 'FR',

  created_at timestamptz not null default now()
);

create index idx_address_org_id on address(organization_id);
create index idx_address_client_id on address(client_id);

create table client_note (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  client_id uuid not null references client(id) on delete cascade,
  author_user_id uuid references users(id) on delete set null,

  note text not null,
  created_at timestamptz not null default now()
);

create index idx_client_note_org_id on client_note(organization_id);
create index idx_client_note_client_id on client_note(client_id);
