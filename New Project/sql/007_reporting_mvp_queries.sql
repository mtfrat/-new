-- Queries base para dashboard MVP de colaboradores.
-- Construidas sobre vistas public ya existentes.

-- 1) Volumen total por cliente y sistema
select
  source_system,
  client_key,
  client_name,
  count(*) as total_rows,
  max(fetched_at) as last_activity_at
from public.smartlead_heyreach_client_outreach_unified
group by
  source_system,
  client_key,
  client_name
order by source_system, total_rows desc;

-- 2) Actividad diaria por cliente (ultimos 30 dias)
select
  date_trunc('day', fetched_at) as day,
  source_system,
  client_key,
  client_name,
  count(*) as rows_count
from public.smartlead_heyreach_client_outreach_unified
where fetched_at >= now() - interval '30 days'
group by
  date_trunc('day', fetched_at),
  source_system,
  client_key,
  client_name
order by day desc, source_system, client_key;

-- 3) Ranking de sender/workspace por cliente
select
  source_system,
  client_key,
  client_name,
  sender_group,
  sender_account,
  count(*) as rows_count,
  max(fetched_at) as last_activity_at
from public.smartlead_heyreach_client_outreach_unified
group by
  source_system,
  client_key,
  client_name,
  sender_group,
  sender_account
order by rows_count desc
limit 200;

-- 4) Chequeo de frescura de ingesta por vista overview
select
  'smartlead' as source_system,
  client_key,
  client_name,
  max(last_fetched_at) as last_fetched_at
from public.smartlead_clients_overview
group by client_key, client_name

union all

select
  'heyreach' as source_system,
  client_key,
  client_name,
  max(last_fetched_at) as last_fetched_at
from public.heyreach_clients_overview
group by client_key, client_name
order by source_system, client_key;

-- 5) Registros sin cliente asignado (deberia tender a cero)
select
  source_system,
  count(*) as unresolved_rows
from public.smartlead_heyreach_client_outreach_unified
where client_id is null
group by source_system;
