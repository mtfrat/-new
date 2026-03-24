# Rules Quality Gates

Gates obligatorios para aprobar reglas de matching.

## Gate 1 - Existencia en datos reales
- [ ] Cada valor exacto de regla existe en snapshots `raw` recientes.
- [ ] Los fallbacks (`domain` o `workspace_name`) corresponden a convenciones reales del cliente.

## Gate 2 - Prioridad
- [ ] Reglas exactas usan prioridad mas alta (numero menor) que fallbacks amplios.
- [ ] No hay dos reglas activas equivalentes con misma prioridad para distinto cliente.

## Gate 3 - Cobertura
- [ ] Cada cliente activo tiene al menos una regla util por provider que use.
- [ ] No hay cuentas sender huerfanas sin regla esperada (cuando debian mapearse).

## Gate 4 - Seguridad
- [ ] `credential_key` no contiene secretos reales.
- [ ] No se agregaron datos sensibles innecesarios en `metadata`.

## Gate 5 - Coherencia final
- [ ] La resolucion de cliente esperada coincide con la estrategia exacto -> fallback.
- [ ] No hay contradiccion con `codex/PROJECT_CONTEXT.md` y docs de onboarding.
