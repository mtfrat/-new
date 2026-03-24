# Metabase en Hostinger VPS + Embebido (JWT)

Guia para levantar Metabase en el mismo VPS donde ya corre n8n + Traefik y luego embeber dashboards.

## 1) Variables en `/root/.env`

Agrega estas lineas:

```env
METABASE_SUBDOMAIN=bi
METABASE_DB_PASSWORD=CAMBIAR_POR_PASSWORD_LARGA
MB_ENCRYPTION_SECRET_KEY=CAMBIAR_POR_64_HEX
```

Genera `MB_ENCRYPTION_SECRET_KEY`:

```bash
openssl rand -hex 32
```

## 2) Agregar servicios al `/root/docker-compose.yml`

Debajo de `n8n`, agrega:

```yaml
  metabase_db:
    image: postgres:16
    restart: always
    environment:
      - POSTGRES_DB=metabase
      - POSTGRES_USER=metabase
      - POSTGRES_PASSWORD=${METABASE_DB_PASSWORD}
    volumes:
      - metabase_db_data:/var/lib/postgresql/data

  metabase:
    image: metabase/metabase:latest
    restart: always
    depends_on:
      - metabase_db
    labels:
      - traefik.enable=true
      - traefik.http.routers.metabase.rule=Host(`${METABASE_SUBDOMAIN}.${DOMAIN_NAME}`)
      - traefik.http.routers.metabase.tls=true
      - traefik.http.routers.metabase.entrypoints=web,websecure
      - traefik.http.routers.metabase.tls.certresolver=mytlschallenge
      - traefik.http.middlewares.metabase.headers.SSLRedirect=true
      - traefik.http.middlewares.metabase.headers.STSSeconds=315360000
      - traefik.http.middlewares.metabase.headers.browserXSSFilter=true
      - traefik.http.middlewares.metabase.headers.contentTypeNosniff=true
      - traefik.http.middlewares.metabase.headers.forceSTSHeader=true
      - traefik.http.middlewares.metabase.headers.SSLHost=${DOMAIN_NAME}
      - traefik.http.middlewares.metabase.headers.STSIncludeSubdomains=true
      - traefik.http.middlewares.metabase.headers.STSPreload=true
      - traefik.http.routers.metabase.middlewares=metabase@docker
    environment:
      - MB_DB_TYPE=postgres
      - MB_DB_HOST=metabase_db
      - MB_DB_PORT=5432
      - MB_DB_DBNAME=metabase
      - MB_DB_USER=metabase
      - MB_DB_PASS=${METABASE_DB_PASSWORD}
      - MB_SITE_URL=https://${METABASE_SUBDOMAIN}.${DOMAIN_NAME}
      - MB_ENCRYPTION_SECRET_KEY=${MB_ENCRYPTION_SECRET_KEY}
      - MB_JETTY_PORT=3000
```

Y en `volumes:` agrega:

```yaml
  metabase_db_data:
```

## 3) Levantar servicios

```bash
cd /root
docker compose up -d metabase_db metabase
docker compose ps
docker compose logs -f metabase
```

URL esperada:

- `https://bi.TU_DOMAIN`

## 4) Conectar Metabase a Supabase (solo lectura)

Recomendado: crear usuario read-only para BI.

```sql
create role bi_reader login password 'CAMBIAR_PASSWORD';

grant usage on schema public, trf to bi_reader;
grant select on all tables in schema public, trf to bi_reader;
alter default privileges in schema public, trf
grant select on tables to bi_reader;
```

En Metabase, agrega database Postgres con ese usuario.

## 5) Dashboard MVP (fuente)

Usa como base:

- `public.smartlead_heyreach_client_outreach_unified`

Cards minimas:

1. Volumen por cliente
2. Volumen por sender/workspace
3. Ultima actividad (`max(fetched_at)`)
4. Evolucion diaria 30 dias

Las queries base ya estan en:

- `sql/007_reporting_mvp_queries.sql`

## 6) Embebido seguro (JWT)

En Metabase:

1. Admin -> Embedding -> habilitar `Signed embedding`.
2. Copiar `Embedding secret key`.

Ejemplo backend (Node.js):

```js
import jwt from 'jsonwebtoken';

export function getMetabaseEmbedUrl({ dashboardId, params = {} }) {
  const payload = {
    resource: { dashboard: dashboardId },
    params,
    exp: Math.round(Date.now() / 1000) + 60 * 10,
  };

  const token = jwt.sign(payload, process.env.METABASE_EMBED_SECRET);
  return `https://bi.tudominio.com/embed/dashboard/${token}#bordered=true&titled=true`;
}
```

Frontend:

```html
<iframe src="URL_GENERADA_POR_BACKEND" width="100%" height="900" frameborder="0"></iframe>
```

## 7) Backlog sugerido para embebido

1. Deploy Metabase en VPS y hardening basico.
2. Conexion read-only a Supabase.
3. Dashboard MVP con filtros (cliente, source_system, fecha).
4. Endpoint backend que firma JWT de embebido.
5. Vista embebida en app interna.
6. Roles/permisos por colaborador (si aplica).
7. Alertas de frescura de datos.
