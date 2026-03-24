# Schema Map

Mapa rapido del modelo actual.

## core
Tablas:
- `core.clients`
- `core.smartlead_sources`
- `core.heyreach_sources`
- `core.smartlead_client_rules`
- `core.heyreach_client_rules`

Funciones:
- `core.resolve_smartlead_client(p_sender_email_account, p_sender_email_domain)`
- `core.resolve_heyreach_client(p_linkedin_sender_account, p_workspace_name)`

Objetivo:
- Configuracion y matching de cliente.

## raw
Smartlead:
- `raw.smartlead_ingest_runs`
- `raw.smartlead_sender_email_accounts`
- `raw.smartlead_entities`

Heyreach:
- `raw.heyreach_ingest_runs`
- `raw.heyreach_workspaces`
- `raw.heyreach_linkedin_sender_accounts`
- `raw.heyreach_entities`

Objetivo:
- Persistir datos crudos y corridas.

## trf
Vistas:
- `trf.smartlead_sender_accounts_resolved`
- `trf.smartlead_entities_enriched`
- `trf.heyreach_sender_accounts_resolved`
- `trf.heyreach_entities_enriched`

Objetivo:
- Enriquecer datos y resolver cliente.

## public
Vistas:
- `public.smartlead_clients_overview`
- `public.heyreach_clients_overview`
- `public.smartlead_client_outreach_unified`
- `public.heyreach_client_outreach_unified`
- `public.smartlead_heyreach_client_outreach_unified`

Objetivo:
- Exponer datasets listos para BI/reporting.
