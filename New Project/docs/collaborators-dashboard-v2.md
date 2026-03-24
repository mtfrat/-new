# Dashboard de Colaboradores V2 (metricas utiles)

Objetivo: reemplazar cards "de conteo plano" por metricas operativas que sirvan en el dia a dia.

## 1) Ejecutar SQL V2 en Supabase

En SQL Editor, ejecutar:

- [sql/009_collaborators_dashboard_v2.sql](/Users/martinfraticelli/Documents/New%20Project/sql/009_collaborators_dashboard_v2.sql)

Esto crea la vista:

- `public.collaborators_sender_health_latest`

## 2) Crear/actualizar cards en Metabase

Usar las 4 queries del mismo archivo `009` (seccion Card 1..4):

1. KPI por cliente/sistema  
2. Top colaboradores  
3. Cuentas con problemas  
4. Frescura de ingesta  

## 3) Visual recomendada por card

1. KPI por cliente/sistema: tabla  
2. Top colaboradores: tabla o bar chart  
3. Cuentas con problemas: tabla (alertas)  
4. Frescura de ingesta: tabla con `hours_since_last_fetch`  

## 4) Que mejora respecto al dashboard anterior

- Mide salud de cuentas (active/auth), no solo volumen de filas.
- Muestra actividad accionable (`active_campaigns`, `daily_sent_count`) por colaborador.
- Incluye una vista de problemas operativos.
- Incluye SLA de frescura de datos.

## 5) Limitacion actual (importante)

Estas metricas siguen basadas en snapshots de sender accounts.
Para tener performance real de outreach (mensajes, replies, meetings, etc.), hay que sumar endpoints de actividad real en `metadata.entity_endpoints` y volver a correr `*_sync_entities`.
