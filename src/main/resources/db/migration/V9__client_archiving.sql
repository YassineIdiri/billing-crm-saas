alter table client
  add column if not exists archived_at timestamptz;

create index if not exists idx_client_org_archived_at
  on client(organization_id, archived_at);
