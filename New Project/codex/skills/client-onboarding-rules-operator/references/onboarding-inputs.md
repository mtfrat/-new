# Onboarding Inputs

Datos minimos requeridos para onboarding confiable.

## Cliente (`core.clients`)
- `client_key` unico, tecnico y estable.
- `client_name` legible para reporting.
- `is_active` (normalmente `true`).

## Source Smartlead (`core.smartlead_sources`)
- `source_key`
- `source_name`
- `credential_key` (nombre de env var, no secreto)
- `is_active`
- `metadata` opcional

## Source Heyreach (`core.heyreach_sources`)
- `source_key`
- `source_name`
- `credential_key` (nombre de env var, no secreto)
- `is_active`
- `metadata` opcional

## Reglas Smartlead (`core.smartlead_client_rules`)
Se necesita al menos uno:
- `sender_email_account` (exacto)
- `sender_email_domain` (fallback)

## Reglas Heyreach (`core.heyreach_client_rules`)
Se necesita al menos uno:
- `linkedin_sender_account` (exacto)
- `workspace_name` (fallback)

## Validacion previa recomendada
Antes de crear reglas, confirmar que nombres reales ya existen en `raw` mediante workflows catalogo.
