-- Aplica reglas reales para VS/TOFI y valida resolucion de clientes.
-- Este script es idempotente.
--
-- Requiere:
-- 1) core.clients con client_key VS y TOFI
-- 2) core.*_sources cargadas
-- 3) raw.heyreach_* ya pobladas por workflow catalogo
-- 4) raw.smartlead_sender_email_accounts poblada (si no, la parte Smartlead queda en no-op)

-- 1) Heyreach por workspace_name (default MVP)
insert into core.heyreach_client_rules (
  client_id,
  workspace_name,
  priority,
  is_active
)
select
  c.id,
  'Heyreach VS Main',
  10,
  true
from core.clients c
where c.client_key = 'VS'
  and not exists (
    select 1
    from core.heyreach_client_rules r
    where r.client_id = c.id
      and r.workspace_name = 'Heyreach VS Main'
      and r.linkedin_sender_account is null
  );

insert into core.heyreach_client_rules (
  client_id,
  workspace_name,
  priority,
  is_active
)
select
  c.id,
  'Heyreach TOFI Main',
  10,
  true
from core.clients c
where c.client_key = 'TOFI'
  and not exists (
    select 1
    from core.heyreach_client_rules r
    where r.client_id = c.id
      and r.workspace_name = 'Heyreach TOFI Main'
      and r.linkedin_sender_account is null
  );

-- 2) Smartlead por sender_email_account exacto (prioridad alta)
with latest_smartlead_sender_accounts as (
  select distinct on (source_account_id, sender_email_account_id)
    source_account_id,
    lower(sender_email_account) as sender_email_account,
    sender_email_domain
  from raw.smartlead_sender_email_accounts
  order by source_account_id, sender_email_account_id, fetched_at desc
)
insert into core.smartlead_client_rules (
  client_id,
  sender_email_account,
  sender_email_domain,
  priority,
  is_active
)
select
  c.id,
  s.sender_email_account,
  s.sender_email_domain,
  10,
  true
from latest_smartlead_sender_accounts s
join core.smartlead_sources src
  on src.id = s.source_account_id
join core.clients c
  on (src.source_key = 'smartlead_vs_main' and c.client_key = 'VS')
  or (src.source_key = 'smartlead_tofi_main' and c.client_key = 'TOFI')
where not exists (
  select 1
  from core.smartlead_client_rules r
  where r.client_id = c.id
    and lower(r.sender_email_account) = s.sender_email_account
);

-- 3) Smartlead por dominio como fallback (prioridad menor)
with latest_smartlead_sender_accounts as (
  select distinct on (source_account_id, sender_email_account_id)
    source_account_id,
    sender_email_domain
  from raw.smartlead_sender_email_accounts
  where sender_email_domain is not null
  order by source_account_id, sender_email_account_id, fetched_at desc
)
insert into core.smartlead_client_rules (
  client_id,
  sender_email_domain,
  priority,
  is_active
)
select distinct
  c.id,
  lower(s.sender_email_domain),
  20,
  true
from latest_smartlead_sender_accounts s
join core.smartlead_sources src
  on src.id = s.source_account_id
join core.clients c
  on (src.source_key = 'smartlead_vs_main' and c.client_key = 'VS')
  or (src.source_key = 'smartlead_tofi_main' and c.client_key = 'TOFI')
where not exists (
  select 1
  from core.smartlead_client_rules r
  where r.client_id = c.id
    and r.sender_email_account is null
    and lower(r.sender_email_domain) = lower(s.sender_email_domain)
);

-- 4) Validaciones
select
  source_key,
  workspace_name,
  linkedin_sender_account,
  client_key,
  client_name,
  fetched_at
from trf.heyreach_sender_accounts_resolved
where source_key in ('heyreach_VS_main', 'heyreach_TOFI_main')
order by fetched_at desc;

select
  source_key,
  sender_email_account,
  sender_email_domain,
  client_key,
  client_name,
  fetched_at
from trf.smartlead_sender_accounts_resolved
where source_key in ('smartlead_vs_main', 'smartlead_tofi_main')
order by fetched_at desc;

select
  'heyreach' as source_system,
  count(*) as unresolved_rows
from trf.heyreach_sender_accounts_resolved
where client_id is null

union all

select
  'smartlead' as source_system,
  count(*) as unresolved_rows
from trf.smartlead_sender_accounts_resolved
where client_id is null;
