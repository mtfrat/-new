-- Crea/actualiza un usuario read-only para BI (Metabase).
-- IMPORTANTE: reemplaza la password antes de ejecutar.

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'bi_reader') then
    create role bi_reader login password 'CHANGE_ME_STRONG_PASSWORD';
  else
    alter role bi_reader login password 'CHANGE_ME_STRONG_PASSWORD';
  end if;
end $$;

grant usage on schema core, public, trf to bi_reader;
grant select on all tables in schema core, public, trf to bi_reader;
grant select on all sequences in schema core, public, trf to bi_reader;
grant execute on all functions in schema core to bi_reader;

alter default privileges in schema core, public, trf
grant select on tables to bi_reader;

alter default privileges in schema core, public, trf
grant select on sequences to bi_reader;

alter default privileges in schema core
grant execute on functions to bi_reader;
