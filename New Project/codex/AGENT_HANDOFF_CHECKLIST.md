# Agent Handoff Checklist

Checklist obligatorio antes de cerrar cualquier tarea en este repo.

## 1) Alcance y skill
- [ ] La tarea se mapeo a una de las skills de `codex/skills/`.
- [ ] Se siguio el procedimiento de la skill correspondiente.
- [ ] Si la tarea no encaja en una skill, se documento el criterio en `codex/PROJECT_CONTEXT.md`.

## 2) Seguridad y datos
- [ ] No se incluyeron secretos ni credenciales reales en archivos versionados.
- [ ] `credential_key` sigue representando nombre de variable de entorno.
- [ ] `payload` en `raw.*` no fue truncado ni alterado de forma destructiva.

## 3) SQL y contratos
- [ ] Se respeto el orden logico de SQL (config -> raw -> trf/public).
- [ ] La resolucion de cliente sigue en SQL (`core.resolve_*_client` + `core.*_client_rules`).
- [ ] No hay breaking changes no acordados en vistas `public.*`.

## 4) Workflows n8n (si aplica)
- [ ] El patron multi-cuenta por `credential_key` se mantiene.
- [ ] La normalizacion de sender accounts cubre payloads esperados.
- [ ] Inserciones en `raw.*` conservan campos clave y `fetched_at`.

## 5) Onboarding/rules (si aplica)
- [ ] Se verifico snapshot catalogo antes de cargar reglas.
- [ ] Matching exacto tiene prioridad sobre fallback.
- [ ] Reglas activas no generan colisiones obvias por prioridad.

## 6) Evidencia y continuidad
- [ ] Quedo evidencia de validacion (consultas, checks o razonamiento explicito).
- [ ] Si hubo decision nueva, se agrego entrada en `codex/DECISION_LOG.md`.
- [ ] Se actualizaron docs en `codex/` cuando cambio arquitectura o contrato.
