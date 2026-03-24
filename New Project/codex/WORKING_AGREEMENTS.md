# Working Agreements

## Objetivo
Estas reglas son obligatorias para cualquier agente que modifique este repo.
Se prioriza consistencia del pipeline por sobre velocidad de cambios.

## Reglas obligatorias
1. No secretos en repo
- No guardar API keys, tokens ni credenciales reales en SQL, docs o workflows.
- `credential_key` solo puede contener nombres de variables de entorno.

2. Resolver cliente en SQL
- No duplicar logica de asignacion de cliente en nodos n8n.
- Usar y mantener funciones `core.resolve_*_client` y reglas en `core.*_client_rules`.

3. Preservar payload crudo
- No truncar ni transformar destructivamente `payload` en `raw.*`.
- Mantener `payload` completo en JSONB para trazabilidad.

4. Compatibilidad en vistas publicas
- Evitar breaking changes en vistas `public.*` usadas por BI.
- Si un cambio de columnas es inevitable, registrar decision en `DECISION_LOG.md`.

5. Orden de SQL
- Mantener orden logico: schemas/config -> raw tables -> trf/public views.
- Evitar dependencias circulares entre vistas.

6. Cambios en workflows
- Mantener patron multi-cuenta por `credential_key`.
- Validar que normalizacion de sender accounts siga siendo robusta ante payloads variables.

7. Documentacion minima viva
- Actualizar `codex/PROJECT_CONTEXT.md` cuando cambie arquitectura o contratos.
- Registrar tradeoffs relevantes en `codex/DECISION_LOG.md`.

## Flujo de trabajo obligatorio
1. Identificar skill aplicable en `codex/skills/`.
2. Ejecutar procedimiento de esa skill.
3. Pasar checklist de handoff completo.
4. Si hubo decision nueva, registrar en `DECISION_LOG.md`.

## Definicion de incumplimiento
Un cambio se considera incompleto si no cumple cualquiera de:
- Sin skill aplicada o sin contexto actualizado.
- Sin validaciones obligatorias.
- Con riesgo de secreto expuesto.
- Con regresion no documentada en vistas `public`.
