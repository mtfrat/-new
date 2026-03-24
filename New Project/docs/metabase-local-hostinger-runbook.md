# Runbook: Metabase Local En Hostinger (Sin Subdominio)

Este flujo levanta Metabase como servicio separado en tu VPS, sin tocar Traefik ni publicar dominio.
Acceso por tunel SSH desde tu Mac.

## 0) Archivos que ya quedan listos en este repo

- Compose adicional: [ops/metabase/docker-compose.metabase-local.yml](/Users/martinfraticelli/Documents/New%20Project/ops/metabase/docker-compose.metabase-local.yml)
- SQL usuario BI read-only: [sql/008_create_bi_reader.sql](/Users/martinfraticelli/Documents/New%20Project/sql/008_create_bi_reader.sql)
- Queries dashboard MVP: [sql/007_reporting_mvp_queries.sql](/Users/martinfraticelli/Documents/New%20Project/sql/007_reporting_mvp_queries.sql)

## 1) Subir compose adicional al VPS

Desde tu Mac:

```bash
scp "/Users/martinfraticelli/Documents/New Project/ops/metabase/docker-compose.metabase-local.yml" \
  root@69.62.100.213:/root/docker-compose.metabase-local.yml
```

## 2) Completar variables en `/root/.env`

Entrar por SSH al VPS y editar:

```env
METABASE_DB_PASSWORD=una_password_larga_unica
MB_ENCRYPTION_SECRET_KEY=hex_64
```

Generar key:

```bash
openssl rand -hex 32
```

## 3) Levantar Metabase sin tocar tu stack actual

En VPS:

```bash
cd /root
docker compose -f docker-compose.yml -f docker-compose.metabase-local.yml up -d metabase_db metabase
docker compose -f docker-compose.yml -f docker-compose.metabase-local.yml ps
docker compose -f docker-compose.yml -f docker-compose.metabase-local.yml logs -f metabase
```

Objetivo: contenedores `metabase_db` y `metabase` en `Up`.

## 4) Abrir tunel SSH desde tu Mac

En otra terminal local:

```bash
ssh -L 3001:127.0.0.1:3001 root@69.62.100.213
```

Abrir navegador:

- `http://localhost:3001`

## 5) Setup inicial en Metabase

1. Crear usuario admin en Metabase.
2. En Supabase, ejecutar [sql/008_create_bi_reader.sql](/Users/martinfraticelli/Documents/New%20Project/sql/008_create_bi_reader.sql) (recorda cambiar la password).
3. En Metabase -> Add database -> Postgres:
- Host: tu host de Supabase
- DB: `postgres`
- User: `bi_reader`
- Password: la que seteaste en `008`
- SSL: habilitado

## 6) Validar que se ven stats

En SQL editor de Metabase ejecutar:

```sql
select
  source_system,
  client_key,
  client_name,
  count(*) as total_rows,
  max(fetched_at) as last_activity_at
from public.smartlead_heyreach_client_outreach_unified
group by source_system, client_key, client_name
order by source_system, total_rows desc;
```

Si devuelve filas, el flujo quedo OK.

## 7) Armar dashboard MVP (4 cards)

Tomar queries desde [sql/007_reporting_mvp_queries.sql](/Users/martinfraticelli/Documents/New%20Project/sql/007_reporting_mvp_queries.sql):

1. Volumen por cliente/sistema
2. Actividad diaria 30 dias
3. Ranking sender/workspace
4. Frescura de ingesta

## 8) Mantener datos frescos

En n8n deben quedar activos:

- `smartlead_sync_sender_accounts`
- `heyreach_sync_sender_accounts`
- `smartlead_sync_entities`
- `heyreach_sync_entities`

## 9) Cuando quieras pasar a subdominio

Despues migras a Traefik + dominio `bi.*` sin perder el contenido de Metabase.
La base de Metabase queda persistida en `metabase_db_data`.
