# Blueprint de implementacion en n8n

## Objetivo

Armar dos pipelines de ingesta:

- Smartlead -> `raw.*`
- Heyreach -> `raw.*`

Luego resolver cliente en SQL y exponer vistas en `trf` y `public`.

## Recomendacion de arquitectura

Usar esta separacion:

1. `core`
   - clientes
   - cuentas fuente
   - reglas de matching
2. `raw`
   - datos crudos por proveedor
   - una tabla de corridas por proveedor
3. `trf`
   - vistas enriquecidas con cliente resuelto
4. `public`
   - vistas finales para BI / dashboards / consumo de negocio

## Workflows n8n sugeridos

### 1. Smartlead - catalogos base

Workflow: `smartlead_sync_sender_accounts`

Pasos:

1. Cron.
2. Postgres node:
   - `select * from core.smartlead_sources where is_active = true`
3. Split in Batches.
4. HTTP Request a Smartlead usando la credencial de esa cuenta.
5. Code node:
   - normalizar `sender_email_account`
   - extraer ids
   - adjuntar `source_account_id`
6. Postgres node:
   - insert en `raw.smartlead_sender_email_accounts`
7. Postgres node:
   - actualizar `raw.smartlead_ingest_runs`

### 2. Smartlead - entidades raw

Workflow: `smartlead_sync_entities`

Pasos:

1. Cron.
2. Leer `core.smartlead_sources`.
3. Por cada cuenta, iterar endpoints que quieras trackear:
   - campaigns
   - leads
   - conversations
   - messages
4. Guardar cada item en `raw.smartlead_entities`.
5. Mantener `payload` completo en JSONB.
6. Guardar `resource_type`, `resource_id`, `sender_email_account_id`, `sender_email_account`.

### 3. Heyreach - catalogos base

Workflow: `heyreach_sync_sender_accounts`

Pasos:

1. Cron.
2. Postgres node:
   - `select * from core.heyreach_sources where is_active = true`
3. Split in Batches.
4. HTTP Request a Heyreach.
5. Traer workspaces y LinkedIn sender accounts.
6. Insertar en:
   - `raw.heyreach_workspaces`
   - `raw.heyreach_linkedin_sender_accounts`

### 4. Heyreach - entidades raw

Workflow: `heyreach_sync_entities`

Pasos:

1. Cron.
2. Leer `core.heyreach_sources`.
3. Por cada cuenta, iterar endpoints de Heyreach que quieras persistir.
4. Insertar cada item en `raw.heyreach_entities`.
5. Guardar siempre:
   - `workspace_id`
   - `workspace_name`
   - `linkedin_sender_account_id`
   - `linkedin_sender_account`
   - `payload`

## Como resolver clientes

### Smartlead

Regla:

- primero matchear por `sender_email_account`
- si no alcanza, por `sender_email_domain`

Tabla:

- `core.smartlead_client_rules`

### Heyreach

Regla:

- primero matchear por `linkedin_sender_account`
- si no alcanza, por `workspace_name`

Tabla:

- `core.heyreach_client_rules`

## Orden MVP recomendado

Si queres llegar rapido a algo usable, haria esto:

1. Ejecutar `sql/001_schemas_and_config.sql`
2. Ejecutar `sql/002_raw_tables.sql`
3. Cargar manualmente:
   - `core.clients`
   - `core.smartlead_sources`
   - `core.heyreach_sources`
4. Construir solo los workflows de catalogos base.
5. Crear reglas en:
   - `core.smartlead_client_rules`
   - `core.heyreach_client_rules`
6. Ejecutar `sql/003_trf_and_public_views.sql`
7. Validar que las vistas ya resuelvan cliente bien.
8. Recien ahi sumar el resto de endpoints raw.

## Criterios para no complicarse al principio

- Guardar `payload` completo en JSONB.
- No normalizar todas las entidades desde el dia 1.
- Resolver cliente en SQL, no en n8n.
- Dejar la logica de transformacion en vistas antes que en nodos visuales.

## Proximo paso sugerido

El siguiente paso concreto seria:

1. correr estos SQL en Supabase
2. cargar dos o tres cuentas fuente de prueba
3. armar el workflow `smartlead_sync_sender_accounts`
4. verificar que las vistas `trf` ya asignen cliente correctamente
