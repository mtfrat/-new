---
name: client-onboarding-rules-operator
description: Usar para alta de clientes, sources y reglas de matching Smartlead/Heyreach, incluyendo validaciones de calidad antes de dejar reglas activas.
---

# Client Onboarding Rules Operator

## Cuando usarla
Usar para tareas de onboarding y reglas:
- alta/actualizacion de `core.clients`
- alta/actualizacion de `core.smartlead_sources` y `core.heyreach_sources`
- carga y ajuste de `core.smartlead_client_rules` y `core.heyreach_client_rules`

No usar para cambios estructurales de schema o vistas (usar `supabase-pipeline-maintainer`).
Idioma por defecto de trabajo y salida: espanol.

## Entradas requeridas
- Lista de clientes a crear/actualizar (`client_key`, `client_name`).
- Sources por provider (`source_key`, `source_name`, `credential_key`, metadata opcional).
- Criterio de matching por cliente (exacto y/o fallback).
- Confirmacion de que ya existen snapshots catalogo en `raw`.

## Procedimiento
1. Recolectar insumos
- Usar `references/onboarding-inputs.md` para validar datos minimos.

2. Cargar base
- Preparar inserts/updates de `core.clients` y `core.*_sources`.
- Asegurar que `credential_key` sea nombre de env var.

3. Verificar catalogo antes de reglas
- Confirmar datos reales en:
  - `raw.smartlead_sender_email_accounts`
  - `raw.heyreach_workspaces`
  - `raw.heyreach_linkedin_sender_accounts`

4. Crear reglas
- Priorizar reglas exactas con `priority` mas alta (numero menor).
- Agregar fallback solo cuando sea necesario y controlado.

5. Validar calidad
- Ejecutar gates de `references/rules-quality-gates.md`.

6. Cierre
- Registrar decisiones relevantes en `codex/DECISION_LOG.md`.
- Pasar `codex/AGENT_HANDOFF_CHECKLIST.md`.

## Validaciones obligatorias
- No activar reglas sin snapshot catalogo previo.
- Matching exacto antes de fallback.
- `credential_key` sin secretos.
- No colisiones obvias de reglas activas por prioridad.

## Definicion de done
La tarea esta done cuando:
- Clientes/sources/rules quedaron cargados y consistentes.
- Reglas pasan quality gates.
- Checklist de handoff completo.

## Errores comunes
- Crear reglas con nombres no presentes en datos raw reales.
- Usar `client_key` inconsistente entre inserts y reglas.
- Poner fallback demasiado amplio con prioridad alta.
- Cargar secretos reales en `credential_key`.
