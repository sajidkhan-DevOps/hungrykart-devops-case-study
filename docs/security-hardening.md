# Server security

The application runs on a single Ubuntu server, so the server itself is the main thing to protect.

## Access

- Deploys are done by a separate **`deploy`** user, not by root.
- **Firewall (UFW)** is active. Only ports 80 and 443 are open for public web traffic.
- The database is **managed Supabase Postgres** (with PostGIS), reached through the Supabase pooler, so no database port is opened on the server.
- Redis runs only inside the Docker Compose network.

## Traffic

Nginx is the public entry point in front of the containers.

**Rate limiting** with `limit_req`:

| Zone | Limit | Burst |
|---|---|---|
| API | 20 requests/second per client | 60 |
| Admin panel | 10 requests/second per client | — |

A client that goes over the limit gets **HTTP 429** instead of reaching the backend.

**Security headers:**
- API: a shared Nginx snippet, `api-security-headers.conf`, is included in the API server block.
- Admin panel: headers are set in the Next.js config, so they ship with the app itself.

## Secrets

- Runtime secrets live in `.env` on the server and are not committed to git.
- The Android release keystore is kept outside the repository and referenced through `key.properties` in each app.
