create or replace view trf.smartlead_sender_accounts_resolved as
with latest_sender_accounts as (
  select distinct on (source_account_id, sender_email_account_id)
    source_account_id,
    sender_email_account_id,
    sender_email_account,
    sender_email_domain,
    status,
    fetched_at,
    payload
  from raw.smartlead_sender_email_accounts
  order by source_account_id, sender_email_account_id, fetched_at desc
)
select
  s.source_account_id,
  src.source_key,
  src.source_name,
  s.sender_email_account_id,
  s.sender_email_account,
  s.sender_email_domain,
  core.resolve_smartlead_client(
    s.sender_email_account,
    s.sender_email_domain
  ) as client_id,
  c.client_key,
  c.client_name,
  s.status,
  s.fetched_at,
  s.payload
from latest_sender_accounts s
join core.smartlead_sources src
  on src.id = s.source_account_id
left join core.clients c
  on c.id = core.resolve_smartlead_client(
    s.sender_email_account,
    s.sender_email_domain
  );

create or replace view trf.smartlead_entities_enriched as
select
  e.id,
  e.source_account_id,
  src.source_key,
  src.source_name,
  e.resource_type,
  e.resource_id,
  e.sender_email_account_id,
  coalesce(e.sender_email_account, s.sender_email_account) as sender_email_account,
  split_part(
    lower(coalesce(e.sender_email_account, s.sender_email_account)),
    '@',
    2
  ) as sender_email_domain,
  core.resolve_smartlead_client(
    coalesce(e.sender_email_account, s.sender_email_account),
    split_part(
      lower(coalesce(e.sender_email_account, s.sender_email_account)),
      '@',
      2
    )
  ) as client_id,
  c.client_key,
  c.client_name,
  e.fetched_at,
  e.payload
from raw.smartlead_entities e
join core.smartlead_sources src
  on src.id = e.source_account_id
left join trf.smartlead_sender_accounts_resolved s
  on s.source_account_id = e.source_account_id
 and s.sender_email_account_id = e.sender_email_account_id
left join core.clients c
  on c.id = core.resolve_smartlead_client(
    coalesce(e.sender_email_account, s.sender_email_account),
    split_part(
      lower(coalesce(e.sender_email_account, s.sender_email_account)),
      '@',
      2
    )
  );

create or replace view trf.heyreach_sender_accounts_resolved as
with latest_sender_accounts as (
  select distinct on (source_account_id, linkedin_sender_account_id)
    source_account_id,
    workspace_id,
    workspace_name,
    linkedin_sender_account_id,
    linkedin_sender_account,
    fetched_at,
    payload
  from raw.heyreach_linkedin_sender_accounts
  order by source_account_id, linkedin_sender_account_id, fetched_at desc
)
select
  s.source_account_id,
  src.source_key,
  src.source_name,
  s.workspace_id,
  s.workspace_name,
  s.linkedin_sender_account_id,
  s.linkedin_sender_account,
  core.resolve_heyreach_client(
    s.linkedin_sender_account,
    s.workspace_name
  ) as client_id,
  c.client_key,
  c.client_name,
  s.fetched_at,
  s.payload
from latest_sender_accounts s
join core.heyreach_sources src
  on src.id = s.source_account_id
left join core.clients c
  on c.id = core.resolve_heyreach_client(
    s.linkedin_sender_account,
    s.workspace_name
  );

create or replace view trf.heyreach_entities_enriched as
select
  e.id,
  e.source_account_id,
  src.source_key,
  src.source_name,
  e.resource_type,
  e.resource_id,
  coalesce(e.workspace_id, s.workspace_id) as workspace_id,
  coalesce(e.workspace_name, s.workspace_name) as workspace_name,
  e.linkedin_sender_account_id,
  coalesce(e.linkedin_sender_account, s.linkedin_sender_account) as linkedin_sender_account,
  core.resolve_heyreach_client(
    coalesce(e.linkedin_sender_account, s.linkedin_sender_account),
    coalesce(e.workspace_name, s.workspace_name)
  ) as client_id,
  c.client_key,
  c.client_name,
  e.fetched_at,
  e.payload
from raw.heyreach_entities e
join core.heyreach_sources src
  on src.id = e.source_account_id
left join trf.heyreach_sender_accounts_resolved s
  on s.source_account_id = e.source_account_id
 and s.linkedin_sender_account_id = e.linkedin_sender_account_id
left join core.clients c
  on c.id = core.resolve_heyreach_client(
    coalesce(e.linkedin_sender_account, s.linkedin_sender_account),
    coalesce(e.workspace_name, s.workspace_name)
  );

create or replace view public.smartlead_clients_overview as
select
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  sender_email_account,
  sender_email_domain,
  count(*) as raw_records,
  max(fetched_at) as last_fetched_at
from trf.smartlead_entities_enriched
group by
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  sender_email_account,
  sender_email_domain;

create or replace view public.heyreach_clients_overview as
select
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  workspace_name,
  linkedin_sender_account,
  count(*) as raw_records,
  max(fetched_at) as last_fetched_at
from trf.heyreach_entities_enriched
group by
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  workspace_name,
  linkedin_sender_account;

create or replace view public.smartlead_client_outreach_unified as
select
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  sender_email_account as sender_account,
  sender_email_domain as sender_group,
  resource_type,
  resource_id,
  fetched_at,
  payload
from trf.smartlead_entities_enriched

;

create or replace view public.heyreach_client_outreach_unified as
select
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  linkedin_sender_account as sender_account,
  workspace_name as sender_group,
  resource_type,
  resource_id,
  fetched_at,
  payload
from trf.heyreach_entities_enriched;

create or replace view public.smartlead_heyreach_client_outreach_unified as
select
  'smartlead'::text as source_system,
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  sender_account,
  sender_group,
  resource_type,
  resource_id,
  fetched_at,
  payload
from public.smartlead_client_outreach_unified

union all

select
  'heyreach'::text as source_system,
  client_id,
  client_key,
  client_name,
  source_key,
  source_name,
  sender_account,
  sender_group,
  resource_type,
  resource_id,
  fetched_at,
  payload
from public.heyreach_client_outreach_unified;
