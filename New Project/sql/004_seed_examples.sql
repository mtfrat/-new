-- Reemplaza estos valores por los reales antes de ejecutar.

insert into core.clients (client_key, client_name)
values
  ('acme', 'Acme'),
  ('globex', 'Globex')
on conflict (client_key) do update
set client_name = excluded.client_name;

insert into core.smartlead_sources (source_key, source_name, credential_key, metadata)
values
  (
    'smartlead_main',
    'Smartlead Main',
    'n8n-smartlead-main',
    '{"owner":"growth"}'::jsonb
  ),
  (
    'smartlead_secondary',
    'Smartlead Secondary',
    'n8n-smartlead-secondary',
    '{"owner":"agency"}'::jsonb
  )
on conflict (source_key) do update
set
  source_name = excluded.source_name,
  credential_key = excluded.credential_key,
  metadata = excluded.metadata;

insert into core.heyreach_sources (source_key, source_name, credential_key, metadata)
values
  (
    'heyreach_main',
    'Heyreach Main',
    'n8n-heyreach-main',
    '{"owner":"growth"}'::jsonb
  )
on conflict (source_key) do update
set
  source_name = excluded.source_name,
  credential_key = excluded.credential_key,
  metadata = excluded.metadata;

insert into core.smartlead_client_rules (
  client_id,
  sender_email_account,
  sender_email_domain,
  priority
)
select
  c.id,
  'sales@acme.com',
  'acme.com',
  10
from core.clients c
where c.client_key = 'acme'
  and not exists (
    select 1
    from core.smartlead_client_rules r
    where r.client_id = c.id
      and r.sender_email_account = 'sales@acme.com'
      and r.sender_email_domain = 'acme.com'
  );

insert into core.smartlead_client_rules (
  client_id,
  sender_email_domain,
  priority
)
select
  c.id,
  'globex.com',
  20
from core.clients c
where c.client_key = 'globex'
  and not exists (
    select 1
    from core.smartlead_client_rules r
    where r.client_id = c.id
      and r.sender_email_domain = 'globex.com'
      and r.sender_email_account is null
  );

insert into core.heyreach_client_rules (
  client_id,
  linkedin_sender_account,
  workspace_name,
  priority
)
select
  c.id,
  'Acme SDR 01',
  'Acme Workspace',
  10
from core.clients c
where c.client_key = 'acme'
  and not exists (
    select 1
    from core.heyreach_client_rules r
    where r.client_id = c.id
      and r.linkedin_sender_account = 'Acme SDR 01'
      and r.workspace_name = 'Acme Workspace'
  );
