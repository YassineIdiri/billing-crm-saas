-- V1__auth_tables.sql
create extension if not exists "uuid-ossp";

create table users (
  id uuid primary key,
  email varchar(255) not null unique,
  password_hash varchar(255) not null,
  created_at timestamptz not null default now()
);

create table refresh_tokens (
  id uuid primary key,
  token_hash varchar(64) not null unique,
  user_id uuid not null references users(id) on delete cascade,
  expires_at timestamptz not null,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);

create index idx_refresh_tokens_user_id on refresh_tokens(user_id);

create table password_reset_tokens (
  id uuid primary key,
  user_id uuid not null references users(id) on delete cascade,
  token_hash varchar(128) not null unique,
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  used_at timestamptz
);

create unique index idx_prt_token_hash on password_reset_tokens(token_hash);
create index idx_prt_user_id on password_reset_tokens(user_id);
create index idx_prt_expires_at on password_reset_tokens(expires_at);
