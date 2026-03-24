# Setup de workflows de entidades en n8n

Estos templates alimentan las tablas `raw.*_entities`:

- `workflows/smartlead_sync_entities.workflow.json`
- `workflows/heyreach_sync_entities.workflow.json`

## Como funcionan

1. Leen `core.*_sources`.
2. Resuelven API key con `$env[credential_key]` y saltean cuentas sin key valida (`xxxx` o vacia).
3. Construyen jobs por endpoint de entidad.
4. Llaman endpoints.
5. Normalizan y guardan en `raw.smartlead_entities` / `raw.heyreach_entities`.

## Endpoints default incluidos

### Smartlead

- `GET https://server.smartlead.ai/api/v1/email-accounts/`
- `resource_type`: `sender_email_accounts_snapshot`

### Heyreach

- `POST https://api.heyreach.io/api/public/li_account/GetAll`
- `resource_type`: `linkedin_accounts_snapshot`

Estos defaults te permiten empezar a poblar `raw.*_entities` ya mismo.

## Import y prueba manual (orden recomendado)

1. Importa en n8n:
- `workflows/smartlead_sync_entities.workflow.json`
- `workflows/heyreach_sync_entities.workflow.json`
2. En cada workflow, asigna tu credencial Postgres a todos los nodos `Postgres`.
3. Ejecuta manualmente `smartlead_sync_entities`.
4. Ejecuta manualmente `heyreach_sync_entities`.
5. Si ambos corren bien, recien ahi activalos con `Active`.

## Configurar endpoints reales por source (recomendado)

Si queres trackear mas entidades (campaigns, leads, etc.), agrega en `metadata` del source un JSON con `entity_endpoints`.

Ejemplo Smartlead (en `core.smartlead_sources.metadata`):

```json
{
  "entity_endpoints": [
    {
      "resource_type": "campaigns",
      "method": "GET",
      "url": "https://server.smartlead.ai/api/v1/campaigns/",
      "array_path": "root",
      "id_path": "id",
      "sender_email_account_id_path": "email_account_id",
      "sender_email_account_path": "from_email"
    }
  ]
}
```

Ejemplo Heyreach (en `core.heyreach_sources.metadata`):

```json
{
  "workspace_id": "heyreach_VS_main",
  "workspace_name": "Heyreach VS Main",
  "entity_endpoints": [
    {
      "resource_type": "linkedin_accounts_snapshot",
      "method": "POST",
      "url": "https://api.heyreach.io/api/public/li_account/GetAll",
      "body": {
        "offset": 0,
        "limit": 1000,
        "keyword": ""
      },
      "array_path": "items",
      "id_path": "id",
      "linkedin_sender_account_id_path": "id",
      "linkedin_sender_account_name_path": "fullName"
    }
  ]
}
```

## Validaciones despues de correrlos

```sql
select count(*) as smartlead_entities_count from raw.smartlead_entities;
select count(*) as heyreach_entities_count from raw.heyreach_entities;

select * from raw.smartlead_entities order by fetched_at desc limit 20;
select * from raw.heyreach_entities order by fetched_at desc limit 20;

select * from trf.smartlead_entities_enriched order by fetched_at desc limit 20;
select * from trf.heyreach_entities_enriched order by fetched_at desc limit 20;

select * from public.smartlead_clients_overview order by last_fetched_at desc limit 20;
select * from public.heyreach_clients_overview order by last_fetched_at desc limit 20;
```

Si ya aplicaste `sql/006_apply_vs_tofi_rules.sql`, luego podes verificar stats con:

- `sql/007_reporting_mvp_queries.sql`
