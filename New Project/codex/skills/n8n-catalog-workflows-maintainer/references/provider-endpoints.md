# Provider Endpoints

Resumen de endpoints catalogo usados actualmente.

## Smartlead
- Metodo: `GET`
- URL: `https://server.smartlead.ai/api/v1/email-accounts/`
- Uso:
  - Obtener listado de sender email accounts.
- Auth:
  - API key resuelta en runtime desde `process.env[credential_key]`.

## Heyreach
- Metodo: `POST`
- URL: `https://api.heyreach.io/api/public/li_account/GetAll`
- Uso:
  - Obtener listado de LinkedIn sender accounts por workspace/source.
- Auth:
  - API key resuelta en runtime desde `process.env[credential_key]`.

## Politica de cambios
- No cambiar endpoint sin validar compatibilidad de payload esperado.
- Si cambia metodo, URL o forma de auth, registrar decision en `codex/DECISION_LOG.md`.
- Si un tenant requiere variante, documentar alcance exacto y fallback.
