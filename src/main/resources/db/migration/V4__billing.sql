-- V4__billing.sql
create extension if not exists pgcrypto;

create table quote (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  client_id uuid not null references client(id),

  status varchar(20) not null default 'DRAFT', -- DRAFT/SENT/ACCEPTED/REJECTED
  issue_date date,
  valid_until date,

  currency varchar(10) not null default 'EUR',
  vat_rate numeric(5,2),
  notes text,

  subtotal_cents bigint not null default 0,
  vat_cents bigint not null default 0,
  total_cents bigint not null default 0,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_quote_org_id on quote(organization_id);
create index idx_quote_org_client on quote(organization_id, client_id);
create index idx_quote_org_status on quote(organization_id, status);

create table quote_line (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null references quote(id) on delete cascade,

  description text not null,
  quantity numeric(12,2) not null default 1,
  unit_price_cents bigint not null default 0,
  line_total_cents bigint not null default 0,
  position int not null default 0
);

create index idx_quote_line_quote on quote_line(quote_id);

create table invoice (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  client_id uuid not null references client(id),
  quote_id uuid references quote(id) on delete set null,

  status varchar(20) not null default 'DRAFT', -- DRAFT/SENT/PAID/OVERDUE
  issue_date date,
  due_date date,

  invoice_number varchar(64),
  currency varchar(10) not null default 'EUR',
  vat_rate numeric(5,2),
  notes text,

  subtotal_cents bigint not null default 0,
  vat_cents bigint not null default 0,
  total_cents bigint not null default 0,

  pdf_object_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_invoice_org_id on invoice(organization_id);
create index idx_invoice_org_client on invoice(organization_id, client_id);
create index idx_invoice_org_status on invoice(organization_id, status);

create unique index ux_invoice_org_number
  on invoice(organization_id, invoice_number)
  where invoice_number is not null;

create table invoice_line (
  id uuid primary key default gen_random_uuid(),
  invoice_id uuid not null references invoice(id) on delete cascade,

  description text not null,
  quantity numeric(12,2) not null default 1,
  unit_price_cents bigint not null default 0,
  line_total_cents bigint not null default 0,
  position int not null default 0
);

create index idx_invoice_line_invoice on invoice_line(invoice_id);

create table invoice_sequence (
  organization_id uuid primary key references organization(id) on delete cascade,
  next_value bigint not null default 1,
  updated_at timestamptz not null default now()
);
