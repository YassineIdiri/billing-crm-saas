-- V5__payments.sql
create extension if not exists pgcrypto;

create table payment (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organization(id) on delete cascade,
  invoice_id uuid references invoice(id) on delete set null,

  status varchar(30) not null default 'PENDING', -- PENDING/SUCCEEDED/FAILED/CANCELED/REFUNDED
  amount_cents bigint not null default 0,
  currency varchar(10) not null default 'EUR',

  provider varchar(30) not null default 'STRIPE',
  stripe_checkout_session_id varchar(255),
  stripe_payment_intent_id varchar(255),
  stripe_charge_id varchar(255),

  paid_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_payment_org_id on payment(organization_id);
create index idx_payment_invoice_id on payment(invoice_id);
create index idx_payment_stripe_pi on payment(stripe_payment_intent_id);
create index idx_payment_stripe_session on payment(stripe_checkout_session_id);

create table stripe_webhook_event (
  id uuid primary key default gen_random_uuid(),
  stripe_event_id varchar(255) not null unique,
  event_type varchar(120) not null,
  received_at timestamptz not null default now(),
  processed_at timestamptz,
  processing_status varchar(30) not null default 'RECEIVED', -- RECEIVED/PROCESSED/FAILED
  last_error text
);

create index idx_stripe_webhook_event_type on stripe_webhook_event(event_type);
create index idx_stripe_webhook_event_status on stripe_webhook_event(processing_status);
