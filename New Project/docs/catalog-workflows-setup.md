# Setup de workflows catalogo en n8n

Estos templates dejan armados los dos workflows catalogo:

- `smartlead_sync_sender_accounts`
- `heyreach_sync_sender_accounts`

Los archivos para importar en n8n estan en:

- `workflows/smartlead_sync_sender_accounts.workflow.json`
- `workflows/heyreach_sync_sender_accounts.workflow.json`

Para entidades:

- `workflows/smartlead_sync_entities.workflow.json`
- `workflows/heyreach_sync_entities.workflow.json`

## Decision de implementacion

Para que un solo workflow soporte multiples cuentas sin guardar secretos en Supabase:

- `core.smartlead_sources.credential_key`
- `core.heyreach_sources.credential_key`

deben contener el nombre de una variable de entorno de n8n, no la API key en si.

Ejemplos:

- `SMARTLEAD_VS_MAIN_API_KEY`
- `SMARTLEAD_TOFI_MAIN_API_KEY`
- `HEYREACH_VS_MAIN_API_KEY`
- `HEYREACH_TOFI_MAIN_API_KEY`

Luego en el host donde corre n8n defines esas variables con los valores reales.

## Antes de importar

### 1. Completa sources reales

En Supabase, completa estas tablas:

- `core.smartlead_sources`
- `core.heyreach_sources`

Cada fila debe tener:

- `source_key`
- `source_name`
- `credential_key`
- `is_active = true`

### 2. Configura variables de entorno en n8n

Ejemplo:

```bash
export SMARTLEAD_VS_MAIN_API_KEY='...'
export SMARTLEAD_TOFI_MAIN_API_KEY='...'
export HEYREACH_VS_MAIN_API_KEY='...'
export HEYREACH_TOFI_MAIN_API_KEY='...'
```

Si usas nodos Code con `$env`, agrega tambien:

```bash
N8N_BLOCK_ENV_ACCESS_IN_NODE=false
```

### 3. Crea una credencial Postgres en n8n

Los workflows usan nodos Postgres para:

- leer `core.*_sources`
- insertar en `raw.*`

Despues de importar, asigna la misma credencial Postgres a todos los nodos Postgres del workflow.

## Como importar

1. Abri n8n.
2. Usa `Import from File`.
3. Importa cada JSON.
4. Conecta la credencial Postgres.
5. Guarda.
6. Ejecuta manualmente una vez antes de activarlo por schedule.

## Que hace cada workflow

### Smartlead

1. Lee `core.smartlead_sources`.
2. Resuelve la API key desde `$env[credential_key]`.
3. Llama a Smartlead para listar email accounts.
4. Normaliza los sender accounts.
5. Inserta en `raw.smartlead_sender_email_accounts`.

### Heyreach

1. Lee `core.heyreach_sources`.
2. Resuelve la API key desde `$env[credential_key]`.
3. Genera un snapshot de workspace en `raw.heyreach_workspaces`.
4. Llama a Heyreach para listar LinkedIn accounts.
5. Normaliza los sender accounts.
6. Inserta en `raw.heyreach_linkedin_sender_accounts`.

## Nota importante sobre Heyreach

En estos templates se asume que:

- cada `source` de Heyreach representa un workspace
- `workspace_name` sale de `source_name`
- `workspace_id` sale de `metadata.workspace_id` si existe, o hace fallback a `source_key`

Esto es consistente con la integracion oficial de Heyreach con n8n, donde cada n8n key es unica por workspace.

## Endpoints usados

### Smartlead

- `GET https://server.smartlead.ai/api/v1/email-accounts/`

### Heyreach

- `POST https://api.heyreach.io/api/public/li_account/GetAll`

Nota:

- este endpoint queda indicado de forma consistente por la integracion oficial de Heyreach para n8n y ejemplos de integracion publicados; si tu tenant usa otra variante, ajustalo en el nodo HTTP Request del workflow.

## Despues de correrlos

Valida en Supabase:

```sql
select * from raw.smartlead_sender_email_accounts order by fetched_at desc limit 20;
select * from raw.heyreach_workspaces order by fetched_at desc limit 20;
select * from raw.heyreach_linkedin_sender_accounts order by fetched_at desc limit 20;
```

Si eso carga bien, el siguiente paso es completar:

- `core.smartlead_client_rules`
- `core.heyreach_client_rules`

usando los nombres reales que ya ingresaron en `raw`.

Para VS/TOFI, el script listo para aplicar reglas y validar es:

- `sql/006_apply_vs_tofi_rules.sql`
