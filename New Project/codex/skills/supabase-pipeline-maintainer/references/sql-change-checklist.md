# SQL Change Checklist

Checklist operativo para cambios SQL del pipeline.

## Antes de cambiar
- [ ] Identificar archivo SQL correcto (`001` a `005`).
- [ ] Identificar tablas, funciones o vistas impactadas.
- [ ] Confirmar si hay impacto en vistas `public` consumidas por BI.

## Durante el cambio
- [ ] Mantener convenciones de nombres y schemas (`core`, `raw`, `trf`, `public`).
- [ ] Evitar introducir secretos o datos sensibles hardcodeados.
- [ ] Mantener `payload` JSONB completo en `raw`.
- [ ] Conservar estrategia de resolucion de cliente en SQL.

## Matching y prioridad
- [ ] Smartlead: `sender_email_account` exacto prioriza sobre dominio.
- [ ] Heyreach: `linkedin_sender_account` exacto prioriza sobre workspace.
- [ ] Revisar `priority` para evitar colisiones obvias.

## Vistas y compatibilidad
- [ ] Revisar columnas en `trf.*` y `public.*`.
- [ ] Evitar quitar/renombrar columnas usadas por reporting sin decision registrada.
- [ ] Si cambia contrato, documentar en `codex/DECISION_LOG.md`.

## Cierre
- [ ] Validar consistencia logica del SQL.
- [ ] Verificar que el flujo de ejecucion sigue siendo viable (`001` -> `003`).
- [ ] Pasar `codex/AGENT_HANDOFF_CHECKLIST.md`.
