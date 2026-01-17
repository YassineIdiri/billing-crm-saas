-- V6__subscriptions.sql
create extension if not exists pgcrypto;

create table plan (
  id uuid primary key default gen_random_uuid(),
  code varchar(30) not null unique, -- FREE/PRO/ENTERPRISE
  label varchar(100) not null,
  stripe_price_id varchar(120),
  active boolean not null default true
);

insert into plan(code, label, stripe_price_id) values
  ('FREE','Free', null),
  ('PRO','Pro', null),
  ('ENTERPRISE','Enterprise', null)
on conflict (code) do nothing;

create table subscription (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  plan_code varchar(30) not null references plan(code),

  status varchar(40) not null default 'INACTIVE', -- INACTIVE/TRIALING/ACTIVE/PAST_DUE/CANCELED
  stripe_subscription_id varchar(255),
  stripe_customer_id varchar(100),

  current_period_start timestamptz,
  current_period_end timestamptz,
  cancel_at_period_end boolean not null default false,
  trial_end timestamptz,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  unique (organization_id)
);

create index idx_subscription_org_id on subscription(organization_id);
create index idx_subscription_stripe_sub_id on subscription(stripe_subscription_id);
create index idx_subscription_status on subscription(status);
