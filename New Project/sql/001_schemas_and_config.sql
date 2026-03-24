create extension if not exists pgcrypto;

create schema if not exists core;
create schema if not exists raw;
create schema if not exists trf;

create table if not exists core.clients (
  id uuid primary key default gen_random_uuid(),
  client_key text not null unique,
  client_name text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists core.smartlead_sources (
  id uuid primary key default gen_random_uuid(),
  source_key text not null unique,
  source_name text not null,
  credential_key text not null,
  is_active boolean not null default true,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists core.heyreach_sources (
  id uuid primary key default gen_random_uuid(),
  source_key text not null unique,
  source_name text not null,
  credential_key text not null,
  is_active boolean not null default true,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists core.smartlead_client_rules (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references core.clients(id),
  sender_email_account text,
  sender_email_domain text,
  priority integer not null default 100,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    sender_email_account is not null
    or sender_email_domain is not null
  )
);

create table if not exists core.heyreach_client_rules (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references core.clients(id),
  linkedin_sender_account text,
  workspace_name text,
  priority integer not null default 100,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    linkedin_sender_account is not null
    or workspace_name is not null
  )
);

create index if not exists idx_smartlead_client_rules_lookup
  on core.smartlead_client_rules (
    is_active,
    priority,
    sender_email_account,
    sender_email_domain
  );

create index if not exists idx_heyreach_client_rules_lookup
  on core.heyreach_client_rules (
    is_active,
    priority,
    linkedin_sender_account,
    workspace_name
  );

create or replace function core.resolve_smartlead_client(
  p_sender_email_account text,
  p_sender_email_domain text
)
returns uuid
language sql
stable
as $$
  select r.client_id
  from core.smartlead_client_rules r
  where r.is_active = true
    and (
      r.sender_email_account is null
      or lower(r.sender_email_account) = lower(p_sender_email_account)
    )
    and (
      r.sender_email_domain is null
      or lower(r.sender_email_domain) = lower(p_sender_email_domain)
    )
  order by
    case when r.sender_email_account is not null then 0 else 1 end,
    case when r.sender_email_domain is not null then 0 else 1 end,
    r.priority asc
  limit 1;
$$;

create or replace function core.resolve_heyreach_client(
  p_linkedin_sender_account text,
  p_workspace_name text
)
returns uuid
language sql
stable
as $$
  select r.client_id
  from core.heyreach_client_rules r
  where r.is_active = true
    and (
      r.linkedin_sender_account is null
      or lower(r.linkedin_sender_account) = lower(p_linkedin_sender_account)
    )
    and (
      r.workspace_name is null
      or lower(r.workspace_name) = lower(p_workspace_name)
    )
  order by
    case when r.linkedin_sender_account is not null then 0 else 1 end,
    case when r.workspace_name is not null then 0 else 1 end,
    r.priority asc
  limit 1;
$$;
