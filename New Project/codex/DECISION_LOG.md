# Decision Log

Registro breve de decisiones para mantener continuidad entre agentes.

## Formato recomendado
- Fecha: YYYY-MM-DD
- Decision
- Contexto
- Impacto
- Estado: vigente | reemplazada

## Entradas

### 2026-03-19 - Crear carpeta codex con contexto y skills core
- Decision
  - Se crea `codex/` como fuente interna para contexto operativo y skills.
- Contexto
  - El repo ya tenia SQL, workflows y docs, pero no un contrato explicito para futuros agentes.
- Impacto
  - Onboarding mas rapido y menor riesgo de cambios inconsistentes.
- Estado
  - vigente

### 2026-03-19 - Guardrails estrictos para agentes
- Decision
  - Todo cambio debe pasar checklist de handoff y validaciones obligatorias por skill.
- Contexto
  - El pipeline depende de consistencia entre SQL, workflows y reglas de onboarding.
- Impacto
  - Menos regressions y mejor trazabilidad de decisiones.
- Estado
  - vigente

### 2026-03-19 - Alcance v1 limitado a core pipeline
- Decision
  - v1 cubre SQL + workflows catalogo + onboarding/rules.
- Contexto
  - Se prioriza operacion del pipeline existente antes de extender a BI avanzada.
- Impacto
  - Entrega inicial compacta y util para ejecucion inmediata.
- Estado
  - vigente
