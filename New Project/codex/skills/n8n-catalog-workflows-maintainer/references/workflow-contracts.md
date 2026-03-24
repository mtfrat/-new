# Workflow Contracts

Contratos funcionales actuales de los workflows catalogo.

## smartlead_sync_sender_accounts
Objetivo:
- Snapshot de sender email accounts por source Smartlead activa.

Contrato de entrada:
- Lee `core.smartlead_sources` con `is_active = true`.
- Requiere `source_account_id`, `source_key`, `source_name`, `credential_key`.

Contrato interno:
- Resuelve API key desde `process.env[credential_key]`.
- Llama endpoint de Smartlead email accounts.
- Normaliza `sender_email_account_id`, `sender_email_account`, `status`, `payload`.

Contrato de salida:
- Inserta en `raw.smartlead_sender_email_accounts`:
  - `source_account_id`
  - `sender_email_account_id`
  - `sender_email_account`
  - `status`
  - `fetched_at`
  - `payload`

## heyreach_sync_sender_accounts
Objetivo:
- Snapshot de workspace + LinkedIn sender accounts por source Heyreach activa.

Contrato de entrada:
- Lee `core.heyreach_sources` con `is_active = true`.
- Requiere `source_account_id`, `source_key`, `source_name`, `credential_key`, `metadata`.

Contrato interno:
- Resuelve API key desde `process.env[credential_key]`.
- Deriva `workspace_id` y `workspace_name` desde metadata con fallback.
- Inserta snapshot de workspace.
- Llama endpoint de LinkedIn accounts.
- Normaliza `linkedin_sender_account_id`, `linkedin_sender_account`, `payload`.

Contrato de salida:
- Inserta en `raw.heyreach_workspaces` y `raw.heyreach_linkedin_sender_accounts`:
  - ids de source/workspace/account
  - nombres legibles
  - `fetched_at`
  - `payload`

## Regla transversal
Cualquier cambio debe preservar:
- Patron multi-cuenta por `credential_key`.
- Persistencia de payload crudo.
- Coherencia de campos usados por vistas SQL.
