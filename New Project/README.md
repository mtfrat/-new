# Pipeline Smartlead + Heyreach en n8n + Supabase

Este workspace queda como punto de partida para implementar el pedido:

- ingesta `raw` desde Smartlead
- ingesta `raw` desde Heyreach
- soporte multi-cuenta por API key
- definicion de clientes por sender accounts
- capa `TRF`
- vistas finales en `public`

## Por donde empezar

El mejor orden para arrancar es este:

1. Definir el modelo de datos en Supabase.
2. Crear las tablas de configuracion para multiples cuentas.
3. Ingerir primero los catálogos de cuentas remitentes:
   - Smartlead sender email accounts
   - Heyreach LinkedIn sender accounts + workspace
4. Resolver cliente por reglas SQL.
5. Ingerir el resto del `raw` como JSONB.
6. Construir la capa `trf` con vistas enriquecidas.
7. Exponer vistas limpias en `public`.

## Archivos

- `sql/001_schemas_and_config.sql`: schemas, clientes, cuentas fuente y reglas de matching.
- `sql/002_raw_tables.sql`: tablas `raw` para Smartlead y Heyreach.
- `sql/003_trf_and_public_views.sql`: vistas `trf` y vistas publicas.
- `sql/004_seed_examples.sql`: ejemplos minimos de clientes, cuentas y reglas.
- `sql/005_load_real_data_template.sql`: template para cargar clientes y cuentas reales.
- `sql/006_apply_vs_tofi_rules.sql`: reglas idempotentes VS/TOFI + validaciones de resolucion.
- `sql/007_reporting_mvp_queries.sql`: queries base para dashboard MVP de colaboradores.
- `sql/008_create_bi_reader.sql`: crea/actualiza rol read-only `bi_reader` para BI/Metabase.
- `sql/009_collaborators_dashboard_v2.sql`: vista y queries V2 con metricas utiles de colaboradores.
- `docs/n8n-pipeline-plan.md`: blueprint de workflows n8n y orden de implementacion.
- `docs/client-onboarding-for-reporting.md`: checklist de informacion necesaria por cliente para reporting.
- `docs/catalog-workflows-setup.md`: como importar y configurar los workflows catalogo en n8n.
- `docs/entities-workflows-setup.md`: como importar y configurar los workflows de entidades en n8n.
- `docs/metabase-hostinger-embed.md`: deploy de Metabase en Hostinger + embebido JWT.
- `docs/metabase-local-hostinger-runbook.md`: runbook local por tunel SSH, sin subdominio.
- `docs/collaborators-dashboard-v2.md`: como reemplazar cards por metricas operativas utiles.
- `workflows/*.workflow.json`: templates importables de workflows catalogo y entidades.
- `ops/metabase/docker-compose.metabase-local.yml`: compose adicional para levantar Metabase sin tocar Traefik.

## Decision importante

Para soportar varias API keys, conviene guardar las credenciales reales en n8n y en Supabase solo metadata de la cuenta fuente:

- nombre de la cuenta
- provider
- `credential_key` o nombre interno de credencial
- estado

Asi evitamos meter secretos en la base.
