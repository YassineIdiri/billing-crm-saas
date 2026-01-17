-- V7__audit.sql
create extension if not exists pgcrypto;

create table audit_log (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references organization(id) on delete cascade,
  user_id uuid references users(id) on delete set null,

  action varchar(120) not null,
  resource_type varchar(80),
  resource_id uuid,

  message text,
  ip varchar(64),

  created_at timestamptz not null default now()
);

create index idx_audit_org_id on audit_log(organization_id);
create index idx_audit_user_id on audit_log(user_id);
create index idx_audit_action on audit_log(action);
create index idx_audit_created_at on audit_log(created_at);
