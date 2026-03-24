---
name: n8n-catalog-workflows-maintainer
description: Usar cuando se modifican workflows catalogo de n8n para Smartlead/Heyreach, su normalizacion de sender accounts o la persistencia en raw tables.
---

# n8n Catalog Workflows Maintainer

## Cuando usarla
Usar para cambios en:
- `workflows/smartlead_sync_sender_accounts.workflow.json`
- `workflows/heyreach_sync_sender_accounts.workflow.json`
- contratos de entrada/salida entre nodos de esos workflows

No usar para cambios SQL estructurales principales (usar `supabase-pipeline-maintainer`).
Idioma por defecto de trabajo y salida: espanol.

## Entradas requeridas
- Objetivo del cambio en workflow.
- Proveedor afectado: Smartlead, Heyreach o ambos.
- Impacto esperado en tablas `raw.*`.
- Riesgo de cambiar formato de normalizacion.

## Procedimiento
1. Entender contrato actual
- Revisar `references/workflow-contracts.md`.
- Revisar `references/provider-endpoints.md`.

2. Modificar workflow
- Mantener patron de lectura de sources activas desde `core.*_sources`.
- Mantener resolucion de API key por `process.env[credential_key]`.
- Ajustar normalizacion solo si mantiene trazabilidad y campos clave.

3. Validar persistencia
- Confirmar inserciones en `raw.*` con campos obligatorios y `fetched_at`.
- Confirmar uso de `on conflict ... do nothing` donde corresponda.

4. Validar consistencia
- Asegurar que el cambio no contradiga docs en `docs/` y `codex/PROJECT_CONTEXT.md`.

5. Cierre
- Registrar decision nueva en `codex/DECISION_LOG.md` si aplica.
- Pasar `codex/AGENT_HANDOFF_CHECKLIST.md`.

## Validaciones obligatorias
- `credential_key` se trata como nombre de env var, nunca como secreto literal.
- Normalizacion robusta ante variaciones de payload.
- Persistencia en `raw.*` conserva ids, nombres y `payload`.
- Ninguna dependencia nueva de secreto en repositorio.

## Definicion de done
La tarea esta done cuando:
- Workflow cumple objetivo sin romper patron multi-cuenta.
- Los contratos de salida hacia SQL siguen consistentes.
- Checklist de handoff completo.

## Errores comunes
- Hardcodear API keys en nodos code/http.
- Cambiar normalizacion sin preservar identificadores estables.
- Romper columnas esperadas por inserts SQL.
- Ignorar diferencias de estructura entre payloads de provider.
