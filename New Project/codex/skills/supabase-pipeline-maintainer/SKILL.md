---
name: supabase-pipeline-maintainer
description: Usar cuando se cambian SQL del pipeline (core/raw/trf/public), funciones de resolucion de cliente o contratos de vistas para reporting.
---

# Supabase Pipeline Maintainer

## Cuando usarla
Usar esta skill para cambios en:
- `sql/*.sql`
- tablas y funciones en `core` o `raw`
- vistas `trf.*` y `public.*`
- reglas de matching por cliente y su prioridad

No usar esta skill para cambios principales en workflows n8n (usar `n8n-catalog-workflows-maintainer`).
Idioma por defecto de trabajo y salida: espanol.

## Entradas requeridas
- Objetivo funcional del cambio.
- SQL objetivo o comportamiento esperado.
- Riesgo de compatibilidad en vistas `public`.
- Confirmacion de si el cambio afecta matching de clientes.

## Procedimiento
1. Entender alcance y dependencias
- Revisar `codex/PROJECT_CONTEXT.md`.
- Revisar `references/schema-map.md`.

2. Preparar cambio SQL
- Aplicar cambio en el archivo SQL correcto, preservando orden y contratos.
- Evitar meter secretos o valores sensibles.

3. Revisar impacto funcional
- Verificar impacto en funciones `core.resolve_*_client`.
- Verificar impacto en vistas `trf.*` y `public.*`.

4. Ejecutar validaciones
- Ejecutar checklist en `references/sql-change-checklist.md`.
- Confirmar que no hay regresion funcional obvia.

5. Cierre
- Si hubo cambio de decision arquitectonica, registrar en `codex/DECISION_LOG.md`.
- Pasar `codex/AGENT_HANDOFF_CHECKLIST.md`.

## Validaciones obligatorias
- No secretos en SQL.
- `payload` JSONB preservado en tablas raw.
- Matching exacto antes de fallback.
- Compatibilidad de vistas `public` mantenida o cambio explicitamente documentado.
- Orden SQL coherente: config -> raw -> trf/public.

## Definicion de done
La tarea esta done cuando:
- El cambio SQL cumple el objetivo funcional.
- Se ejecutaron las validaciones obligatorias.
- No hay rotura de contratos sin registrar.
- Checklist de handoff completo.

## Errores comunes
- Poner logica de matching en n8n en vez de SQL.
- Modificar columnas de `public` sin evaluar consumidores BI.
- Reducir `payload` y perder trazabilidad.
- Romper prioridad exact match vs fallback.
