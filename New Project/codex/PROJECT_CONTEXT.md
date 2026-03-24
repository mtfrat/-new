# Project Context

## Objetivo del proyecto
Este repo define un pipeline de ingesta y transformacion para Smartlead y Heyreach usando n8n + Supabase.
El resultado esperado es exponer vistas limpias en `public` para reporting por cliente.

## Arquitectura actual
La arquitectura se organiza en 4 capas:

1. `core`
- Configuracion: clientes, cuentas fuente, reglas de matching.
- Funciones SQL para resolver cliente.

2. `raw`
- Datos crudos de cada proveedor.
- Tablas de corridas (`*_ingest_runs`) y snapshots/eventos (`payload` JSONB).

3. `trf`
- Vistas enriquecidas que resuelven cliente y unifican campos utiles.

4. `public`
- Vistas finales para BI y dashboards.

## Mapa de SQL y orden de ejecucion
Los scripts estan pensados para ejecutarse en este orden:

1. `sql/001_schemas_and_config.sql`
- Crea schemas (`core`, `raw`, `trf`), tablas base y funciones:
  - `core.resolve_smartlead_client(...)`
  - `core.resolve_heyreach_client(...)`

2. `sql/002_raw_tables.sql`
- Crea tablas crudas, indices y tablas de corridas para Smartlead y Heyreach.

3. `sql/003_trf_and_public_views.sql`
- Crea vistas enriquecidas en `trf` y vistas finales en `public`.

4. `sql/004_seed_examples.sql`
- Seed minimo de ejemplo.

5. `sql/005_load_real_data_template.sql`
- Template para carga de datos reales (clientes, sources, reglas).

## Workflows catalogo existentes
En `workflows/` hay 2 workflows importables:

1. `smartlead_sync_sender_accounts.workflow.json`
- Lee `core.smartlead_sources` activas.
- Resuelve API key desde `process.env[credential_key]`.
- Consulta Smartlead email accounts.
- Normaliza sender accounts e inserta en `raw.smartlead_sender_email_accounts`.

2. `heyreach_sync_sender_accounts.workflow.json`
- Lee `core.heyreach_sources` activas.
- Resuelve API key desde `process.env[credential_key]`.
- Genera snapshot de workspace en `raw.heyreach_workspaces`.
- Consulta Heyreach LinkedIn accounts.
- Normaliza sender accounts e inserta en `raw.heyreach_linkedin_sender_accounts`.

## Convenciones y fuentes de verdad
- Nunca guardar secretos en SQL ni en tablas `core.*_sources`.
- `credential_key` guarda nombre de variable de entorno de n8n.
- La asignacion de cliente se resuelve en SQL con reglas de `core.*_client_rules`.
- Prioridad de matching:
  - Smartlead: `sender_email_account` exacto antes de `sender_email_domain`.
  - Heyreach: `linkedin_sender_account` exacto antes de `workspace_name`.
- Conservar `payload` completo en JSONB en `raw.*`.
- Evitar mover logica de transformacion compleja a n8n si puede resolverse en vistas SQL.

## Entradas de contexto mas importantes
Para cambios futuros, priorizar esta lectura:

1. `README.md`
2. `docs/n8n-pipeline-plan.md`
3. `docs/catalog-workflows-setup.md`
4. `docs/client-onboarding-for-reporting.md`
5. `sql/001..005_*.sql`
6. `workflows/*.workflow.json`

## Contrato interno para agentes
1. Todo cambio debe mapearse a una skill de `codex/skills/` o quedar documentado aqui.
2. Toda tarea cerrada debe pasar por `codex/AGENT_HANDOFF_CHECKLIST.md`.
3. Toda nueva decision de arquitectura se registra en `codex/DECISION_LOG.md`.
