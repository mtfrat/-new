create table if not exists raw.smartlead_ingest_runs (
  id uuid primary key default gen_random_uuid(),
  source_account_id uuid not null references core.smartlead_sources(id),
  workflow_name text not null,
  endpoint_name text not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null default 'running',
  http_status integer,
  next_cursor text,
  records_received integer not null default 0,
  error_message text,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists raw.smartlead_sender_email_accounts (
  id bigserial primary key,
  source_account_id uuid not null references core.smartlead_sources(id),
  ingest_run_id uuid references raw.smartlead_ingest_runs(id),
  sender_email_account_id text not null,
  sender_email_account text not null,
  sender_email_domain text generated always as (
    split_part(lower(sender_email_account), '@', 2)
  ) stored,
  status text,
  fetched_at timestamptz not null default now(),
  payload jsonb not null,
  unique (source_account_id, sender_email_account_id, fetched_at)
);

create index if not exists idx_smartlead_sender_email_accounts_lookup
  on raw.smartlead_sender_email_accounts (
    source_account_id,
    sender_email_account_id,
    fetched_at desc
  );

create index if not exists idx_smartlead_sender_email_accounts_domain
  on raw.smartlead_sender_email_accounts (sender_email_domain);

create table if not exists raw.smartlead_entities (
  id bigserial primary key,
  source_account_id uuid not null references core.smartlead_sources(id),
  ingest_run_id uuid references raw.smartlead_ingest_runs(id),
  resource_type text not null,
  resource_id text,
  sender_email_account_id text,
  sender_email_account text,
  fetched_at timestamptz not null default now(),
  payload jsonb not null,
  payload_hash text
);

create index if not exists idx_smartlead_entities_resource
  on raw.smartlead_entities (
    source_account_id,
    resource_type,
    resource_id,
    fetched_at desc
  );

create index if not exists idx_smartlead_entities_sender
  on raw.smartlead_entities (
    sender_email_account_id,
    fetched_at desc
  );

create unique index if not exists uq_smartlead_entities_snapshot
  on raw.smartlead_entities (
    source_account_id,
    resource_type,
    coalesce(resource_id, ''),
    fetched_at
  );

create table if not exists raw.heyreach_ingest_runs (
  id uuid primary key default gen_random_uuid(),
  source_account_id uuid not null references core.heyreach_sources(id),
  workflow_name text not null,
  endpoint_name text not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null default 'running',
  http_status integer,
  next_cursor text,
  records_received integer not null default 0,
  error_message text,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists raw.heyreach_workspaces (
  id bigserial primary key,
  source_account_id uuid not null references core.heyreach_sources(id),
  ingest_run_id uuid references raw.heyreach_ingest_runs(id),
  workspace_id text not null,
  workspace_name text not null,
  fetched_at timestamptz not null default now(),
  payload jsonb not null,
  unique (source_account_id, workspace_id, fetched_at)
);

create index if not exists idx_heyreach_workspaces_lookup
  on raw.heyreach_workspaces (
    source_account_id,
    workspace_id,
    fetched_at desc
  );

create table if not exists raw.heyreach_linkedin_sender_accounts (
  id bigserial primary key,
  source_account_id uuid not null references core.heyreach_sources(id),
  ingest_run_id uuid references raw.heyreach_ingest_runs(id),
  workspace_id text,
  workspace_name text,
  linkedin_sender_account_id text not null,
  linkedin_sender_account text not null,
  fetched_at timestamptz not null default now(),
  payload jsonb not null,
  unique (source_account_id, linkedin_sender_account_id, fetched_at)
);

create index if not exists idx_heyreach_linkedin_sender_accounts_lookup
  on raw.heyreach_linkedin_sender_accounts (
    source_account_id,
    linkedin_sender_account_id,
    fetched_at desc
  );

create index if not exists idx_heyreach_linkedin_sender_accounts_workspace
  on raw.heyreach_linkedin_sender_accounts (
    workspace_name,
    linkedin_sender_account
  );

create table if not exists raw.heyreach_entities (
  id bigserial primary key,
  source_account_id uuid not null references core.heyreach_sources(id),
  ingest_run_id uuid references raw.heyreach_ingest_runs(id),
  resource_type text not null,
  resource_id text,
  workspace_id text,
  workspace_name text,
  linkedin_sender_account_id text,
  linkedin_sender_account text,
  fetched_at timestamptz not null default now(),
  payload jsonb not null,
  payload_hash text
);

create index if not exists idx_heyreach_entities_resource
  on raw.heyreach_entities (
    source_account_id,
    resource_type,
    resource_id,
    fetched_at desc
  );

create index if not exists idx_heyreach_entities_sender
  on raw.heyreach_entities (
    workspace_name,
    linkedin_sender_account,
    fetched_at desc
  );

create unique index if not exists uq_heyreach_entities_snapshot
  on raw.heyreach_entities (
    source_account_id,
    resource_type,
    coalesce(resource_id, ''),
    fetched_at
  );
