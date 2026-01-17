-- V2__organization_rbac.sql
create extension if not exists pgcrypto;

create table organization (
  id uuid primary key default gen_random_uuid(),
  name varchar(200) not null,
  plan varchar(30) not null default 'FREE',
  default_currency varchar(10) not null default 'EUR',
  default_vat_rate numeric(5,2) not null default 20.00,
  stripe_customer_id varchar(100),
  created_at timestamptz not null default now(),

  -- paramétrage légal / pdf (CDC)
  legal_name varchar(200),
  legal_address text,
  vat_number varchar(64),
  siret varchar(32),
  invoice_footer text,
  logo_object_key text,
  pdf_primary_color varchar(16)
);

create index idx_org_stripe_customer on organization(stripe_customer_id);

create table role (
  id uuid primary key default gen_random_uuid(),
  code varchar(50) not null unique,
  label varchar(100) not null
);

create table permission (
  id uuid primary key default gen_random_uuid(),
  code varchar(80) not null unique
);

create table role_permission (
  role_id uuid not null references role(id) on delete cascade,
  permission_id uuid not null references permission(id) on delete cascade,
  primary key (role_id, permission_id)
);

create table membership (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  organization_id uuid not null references organization(id) on delete cascade,
  role_id uuid not null references role(id),
  created_at timestamptz not null default now(),
  unique (user_id, organization_id)
);

create index idx_membership_org_user on membership(organization_id, user_id);
create index idx_membership_user on membership(user_id);

-- Seeds roles
insert into role(code, label) values
  ('OWNER','Owner'),
  ('ADMIN','Admin'),
  ('MANAGER','Manager'),
  ('MEMBER','Member'),
  ('ACCOUNTANT','Accountant')
on conflict (code) do nothing;

-- Seeds permissions (MVP socle)
insert into permission(code) values
  ('ORG_READ'), ('ORG_WRITE'),
  ('USER_MANAGE'),
  ('CLIENT_READ'), ('CLIENT_WRITE'),
  ('QUOTE_READ'), ('QUOTE_WRITE'),
  ('INVOICE_READ'), ('INVOICE_WRITE'),
  ('PAYMENT_READ'),
  ('SUBSCRIPTION_READ'),
  ('DASHBOARD_READ'),
  ('AUDIT_READ')
on conflict (code) do nothing;

-- OWNER = all
insert into role_permission(role_id, permission_id)
select r.id, p.id
from role r cross join permission p
where r.code='OWNER'
on conflict do nothing;

-- ADMIN
insert into role_permission(role_id, permission_id)
select r.id, p.id
from role r
join permission p on p.code in (
  'ORG_READ','ORG_WRITE','USER_MANAGE',
  'CLIENT_READ','CLIENT_WRITE',
  'QUOTE_READ','QUOTE_WRITE',
  'INVOICE_READ','INVOICE_WRITE',
  'PAYMENT_READ','SUBSCRIPTION_READ',
  'DASHBOARD_READ','AUDIT_READ'
)
where r.code='ADMIN'
on conflict do nothing;

-- MANAGER
insert into role_permission(role_id, permission_id)
select r.id, p.id
from role r
join permission p on p.code in (
  'CLIENT_READ','CLIENT_WRITE',
  'QUOTE_READ','QUOTE_WRITE',
  'INVOICE_READ','INVOICE_WRITE',
  'DASHBOARD_READ'
)
where r.code='MANAGER'
on conflict do nothing;

-- MEMBER
insert into role_permission(role_id, permission_id)
select r.id, p.id
from role r
join permission p on p.code in ('CLIENT_READ','QUOTE_READ','INVOICE_READ')
where r.code='MEMBER'
on conflict do nothing;

-- ACCOUNTANT
insert into role_permission(role_id, permission_id)
select r.id, p.id
from role r
join permission p on p.code in ('CLIENT_READ','INVOICE_READ','PAYMENT_READ','AUDIT_READ','DASHBOARD_READ')
where r.code='ACCOUNTANT'
on conflict do nothing;
