# Informacion que necesitas cargar por cliente

El objetivo de este pipeline es terminar en un dashboard de reporting para colaboradores.
Por eso, al principio solo necesitas la informacion minima para:

1. identificar al cliente
2. identificar desde que cuentas se van a traer datos
3. decirle al sistema como asignar cada sender account al cliente correcto

## 1. Datos minimos del cliente

Para `core.clients`:

- `client_key`
  - identificador tecnico, corto, unico y estable
  - ejemplo: `acme`, `venture_squad`, `estudio_perez`
- `client_name`
  - nombre legible para dashboards
  - ejemplo: `Acme`, `Venture Squad`, `Estudio Perez`
- `is_active`
  - casi siempre `true`

## 2. Datos minimos por cuenta Smartlead

Para `core.smartlead_sources`:

- `source_key`
  - identificador tecnico unico de la cuenta fuente
  - ejemplo: `smartlead_acme_main`
- `source_name`
  - nombre legible
  - ejemplo: `Smartlead Acme Main`
- `credential_key`
  - para los workflows template de este repo, nombre de variable de entorno en n8n
  - ejemplo: `SMARTLEAD_ACME_MAIN_API_KEY`
- `is_active`
  - casi siempre `true`
- `metadata`
  - opcional
  - sirve para owner, notas o tags

Despues, para mapear esa cuenta a un cliente, necesitas al menos una de estas dos:

- `sender_email_account`
  - ejemplo: `ventas@acme.com`
- `sender_email_domain`
  - ejemplo: `acme.com`

## 3. Datos minimos por cuenta Heyreach

Para `core.heyreach_sources`:

- `source_key`
  - ejemplo: `heyreach_acme_main`
- `source_name`
  - ejemplo: `Heyreach Acme Main`
- `credential_key`
  - para los workflows template de este repo, nombre de variable de entorno en n8n
- `is_active`
- `metadata`

Despues, para mapear al cliente, necesitas al menos una de estas dos:

- `linkedin_sender_account`
  - ejemplo: `Acme SDR 01`
- `workspace_name`
  - ejemplo: `Acme Workspace`

## 4. Que conviene pedirle al equipo antes de cargar nada

Por cada cliente:

- nombre visible del cliente
- slug tecnico del cliente
- que cuenta o cuentas de Smartlead le pertenecen
- que email sender accounts usa en Smartlead
- si queres mapear por cuenta exacta o por dominio completo
- que cuenta o cuentas de Heyreach le pertenecen
- que LinkedIn sender accounts usa en Heyreach
- que workspace usa en Heyreach

## 5. Recomendacion para no equivocarte

No cargues reglas hasta haber corrido antes los workflows catalogo:

- `smartlead_sync_sender_accounts`
- `heyreach_sync_sender_accounts`

Primero deja que entren datos reales en:

- `raw.smartlead_sender_email_accounts`
- `raw.heyreach_workspaces`
- `raw.heyreach_linkedin_sender_accounts`

Y recien despues copia exactamente esos nombres en las reglas.

## 6. Regla practica de matching

### Smartlead

Prioridad sugerida:

1. `sender_email_account` exacto
2. `sender_email_domain` como fallback

### Heyreach

Prioridad sugerida:

1. `linkedin_sender_account` exacto
2. `workspace_name` como fallback

## 7. Relacion con el dashboard final

Este modelo ya te deja preparado para armar reporting por:

- cliente
- cuenta fuente
- sender account
- workspace
- volumen de actividad
- ultima fecha de ingesta

Despues podes consumir estas vistas:

- `public.smartlead_clients_overview`
- `public.heyreach_clients_overview`
- `public.smartlead_heyreach_client_outreach_unified`

Y arriba de eso construir:

- dashboard en Looker
- o dashboard template en Metabase en tu VPS Hostinger

## 8. Orden recomendado a partir de ahora

1. Completar `sql/005_load_real_data_template.sql`
2. Cargar clientes reales y sources reales
3. Crear workflows catalogo en n8n
4. Verificar datos en `raw`
5. Crear reglas reales de matching
6. Validar vistas `trf`
7. Crear dashboard base en Looker o Metabase
