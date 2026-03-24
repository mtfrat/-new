-- Dashboard V2 para colaboradores (metricas utiles con datos actuales).
-- Usa snapshots mas recientes de sender accounts (Smartlead + Heyreach).

create or replace view public.collaborators_sender_health_latest as
with smartlead_latest as (
  select distinct on (s.source_account_id, s.sender_email_account_id)
    s.source_account_id,
    s.sender_email_account_id,
    s.sender_email_account,
    s.sender_email_domain,
    s.status,
    s.fetched_at,
    s.payload
  from raw.smartlead_sender_email_accounts s
  order by s.source_account_id, s.sender_email_account_id, s.fetched_at desc
),
smartlead_enriched as (
  select
    'smartlead'::text as source_system,
    l.source_account_id,
    src.source_key,
    src.source_name,
    core.resolve_smartlead_client(
      l.sender_email_account,
      l.sender_email_domain
    ) as client_id,
    c.client_key,
    c.client_name,
    l.sender_email_account as collaborator_account,
    l.sender_email_domain as collaborator_group,
    case
      when lower(coalesce(l.status, '')) in ('active', 'enabled', 'connected') then true
      when lower(coalesce(l.status, '')) in ('inactive', 'disabled', 'disconnected') then false
      else null
    end as account_active,
    case
      when lower(coalesce(l.payload ->> 'is_smtp_success', '')) in ('true', 't', '1') then true
      when lower(coalesce(l.payload ->> 'is_smtp_success', '')) in ('false', 'f', '0') then false
      else null
    end as smtp_ok,
    case
      when lower(coalesce(l.payload ->> 'is_imap_success', '')) in ('true', 't', '1') then true
      when lower(coalesce(l.payload ->> 'is_imap_success', '')) in ('false', 'f', '0') then false
      else null
    end as imap_ok,
    case
      when coalesce(
        l.payload ? 'campaign_count',
        l.payload ? 'active_campaigns',
        l.payload ? 'activeCampaigns'
      ) then coalesce(
        case
          when coalesce(l.payload ->> 'campaign_count', '') ~ '^-?[0-9]+$'
            then (l.payload ->> 'campaign_count')::int
          else null
        end,
        case
          when coalesce(l.payload ->> 'active_campaigns', '') ~ '^-?[0-9]+$'
            then (l.payload ->> 'active_campaigns')::int
          else null
        end,
        case
          when coalesce(l.payload ->> 'activeCampaigns', '') ~ '^-?[0-9]+$'
            then (l.payload ->> 'activeCampaigns')::int
          else null
        end
      )
      else null
    end as active_campaigns,
    coalesce(
      case
        when coalesce(l.payload ->> 'daily_sent_count', '') ~ '^-?[0-9]+$'
          then (l.payload ->> 'daily_sent_count')::int
        else null
      end,
      case
        when coalesce(l.payload ->> 'dailySentCount', '') ~ '^-?[0-9]+$'
          then (l.payload ->> 'dailySentCount')::int
        else null
      end
    ) as daily_sent_count,
    l.fetched_at,
    l.payload
  from smartlead_latest l
  join core.smartlead_sources src
    on src.id = l.source_account_id
  left join core.clients c
    on c.id = core.resolve_smartlead_client(
      l.sender_email_account,
      l.sender_email_domain
    )
),
heyreach_latest as (
  select distinct on (h.source_account_id, h.linkedin_sender_account_id)
    h.source_account_id,
    h.workspace_id,
    h.workspace_name,
    h.linkedin_sender_account_id,
    h.linkedin_sender_account,
    h.fetched_at,
    h.payload
  from raw.heyreach_linkedin_sender_accounts h
  order by h.source_account_id, h.linkedin_sender_account_id, h.fetched_at desc
),
heyreach_enriched as (
  select
    'heyreach'::text as source_system,
    l.source_account_id,
    src.source_key,
    src.source_name,
    core.resolve_heyreach_client(
      l.linkedin_sender_account,
      l.workspace_name
    ) as client_id,
    c.client_key,
    c.client_name,
    l.linkedin_sender_account as collaborator_account,
    l.workspace_name as collaborator_group,
    case
      when lower(coalesce(l.payload ->> 'isActive', '')) in ('true', 't', '1') then true
      when lower(coalesce(l.payload ->> 'isActive', '')) in ('false', 'f', '0') then false
      else null
    end as account_active,
    null::boolean as smtp_ok,
    null::boolean as imap_ok,
    case
      when coalesce(l.payload ->> 'activeCampaigns', '') ~ '^-?[0-9]+$'
        then (l.payload ->> 'activeCampaigns')::int
      else null
    end as active_campaigns,
    null::int as daily_sent_count,
    l.fetched_at,
    l.payload
  from heyreach_latest l
  join core.heyreach_sources src
    on src.id = l.source_account_id
  left join core.clients c
    on c.id = core.resolve_heyreach_client(
      l.linkedin_sender_account,
      l.workspace_name
    )
),
unified as (
  select
    source_system,
    source_account_id,
    source_key,
    source_name,
    client_id,
    client_key,
    client_name,
    collaborator_account,
    collaborator_group,
    account_active,
    case
      when source_system = 'smartlead' and (smtp_ok is not null or imap_ok is not null)
        then coalesce(smtp_ok, true) and coalesce(imap_ok, true)
      when source_system = 'heyreach'
        then case
          when lower(coalesce(payload ->> 'authIsValid', '')) in ('true', 't', '1') then true
          when lower(coalesce(payload ->> 'authIsValid', '')) in ('false', 'f', '0') then false
          else null
        end
      else null
    end as auth_ok,
    active_campaigns,
    daily_sent_count,
    fetched_at,
    payload
  from (
    select * from smartlead_enriched
    union all
    select * from heyreach_enriched
  ) t
)
select * from unified;

-- Card 1: KPI por cliente/sistema (salud + actividad)
select
  source_system,
  client_key,
  client_name,
  count(*) as collaborators_total,
  count(*) filter (where account_active is true) as accounts_active,
  count(*) filter (where auth_ok is false) as auth_errors,
  round(
    100.0 * count(*) filter (where auth_ok is true)
    / nullif(count(*) filter (where auth_ok is not null), 0),
    1
  ) as auth_ok_rate_pct,
  sum(coalesce(active_campaigns, 0)) as active_campaigns_total,
  sum(coalesce(daily_sent_count, 0)) as daily_sent_total,
  max(fetched_at) as last_fetched_at
from public.collaborators_sender_health_latest
group by source_system, client_key, client_name
order by active_campaigns_total desc, collaborators_total desc;

-- Card 2: Top colaboradores (quienes mas actividad tienen)
select
  source_system,
  client_key,
  client_name,
  collaborator_account,
  collaborator_group,
  coalesce(active_campaigns, 0) as active_campaigns,
  coalesce(daily_sent_count, 0) as daily_sent_count,
  account_active,
  auth_ok,
  fetched_at as last_fetched_at
from public.collaborators_sender_health_latest
order by active_campaigns desc, daily_sent_count desc, last_fetched_at desc
limit 100;

-- Card 3: Cuentas con problemas (atencion operativa)
select
  source_system,
  client_key,
  client_name,
  collaborator_account,
  collaborator_group,
  account_active,
  auth_ok,
  coalesce(active_campaigns, 0) as active_campaigns,
  fetched_at as last_fetched_at
from public.collaborators_sender_health_latest
where account_active is false
   or auth_ok is false
order by last_fetched_at desc, source_system, client_key;

-- Card 4: Frescura de ingesta por cliente/sistema
select
  source_system,
  client_key,
  client_name,
  max(fetched_at) as last_fetched_at,
  round(extract(epoch from (now() - max(fetched_at))) / 3600.0, 2) as hours_since_last_fetch
from public.collaborators_sender_health_latest
group by source_system, client_key, client_name
order by hours_since_last_fetch desc;
