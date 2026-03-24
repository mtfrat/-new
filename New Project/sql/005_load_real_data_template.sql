-- Template para cargar datos reales.
-- Reemplaza los valores de ejemplo antes de ejecutar.

-- 1. Clientes
insert into core.clients (client_key, client_name, is_active)
values
  ('VS', 'Venture Squad', true),
  ('TOFI', 'TOFI', true)
on conflict (client_key) do update
set
  client_name = excluded.client_name,
  is_active = excluded.is_active;

-- 2. Cuentas fuente Smartlead
-- Para los workflows template de este repo, credential_key debe ser
-- el nombre de una variable de entorno en n8n que contenga la API key real.
insert into core.smartlead_sources (
  source_key,
  source_name,
  credential_key,
  is_active,
  metadata
)
values
  (
    'smartlead_vs_main',
    'Smartlead VS Main',
    'SMARTLEAD_VS_MAIN_API_KEY',
    true,
    '{}'::jsonb
  ),
  (
    'smartlead_tofi_main',
    'Smartlead TOFI Main',
    'SMARTLEAD_TOFI_MAIN_API_KEY',
    true,
    '{}'::jsonb
  )
on conflict (source_key) do update
set
  source_name = excluded.source_name,
  credential_key = excluded.credential_key,
  is_active = excluded.is_active,
  metadata = excluded.metadata;

-- 3. Cuentas fuente Heyreach
-- Igual criterio: credential_key apunta al nombre de variable de entorno.
insert into core.heyreach_sources (
  source_key,
  source_name,
  credential_key,
  is_active,
  metadata
)
values
  (
    'heyreach_VS_main',
    'Heyreach VS Main',
    'HEYREACH_VS_MAIN_API_KEY',
    true,
    '{}'::jsonb
  ),
  (
    'heyreach_TOFI_main',
    'Heyreach TOFI Main',
    'HEYREACH_TOFI_MAIN_API_KEY',
    true,
    '{}'::jsonb
  )
on conflict (source_key) do update
set
  source_name = excluded.source_name,
  credential_key = excluded.credential_key,
  is_active = excluded.is_active,
  metadata = excluded.metadata;

-- 4. Reglas de mapping
-- Para VS/TOFI usa:
-- sql/006_apply_vs_tofi_rules.sql
--
-- Este archivo 005 queda enfocado en carga de clientes + cuentas fuente.
-- Asi evitamos insertar reglas demo por error.

-- 5. Chequeos rapidos
select * from core.clients order by client_name;
select * from core.smartlead_sources order by source_name;
select * from core.heyreach_sources order by source_name;
