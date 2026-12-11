# Server security

The platform runs on a single Ubuntu server, so the server itself is the main thing to protect.

## Access

- **SSH keys only.** `PasswordAuthentication no`, `PermitRootLogin no`.
- **Separate users.** A personal admin user with limited `sudo`, and a `deploy` user that can only run Docker and the deploy script.
- **Service user without a login shell** owns the application directory (`/usr/sbin/nologin`).
- **Firewall (UFW):** only 22, 80 and 443 are open. PostgreSQL and Redis are never exposed to the internet.

## Traffic

- **Nginx** is the only public entry point. Containers bind to `127.0.0.1`.
- **TLS** from Let's Encrypt with automatic renewal; HTTP redirects to HTTPS.
- Security headers (`Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options`) and a request body size limit.
- Rate limiting on authentication endpoints.

## Secrets

- Secrets live only in `.env` files on the server with `chmod 600`, owned by the service user.
- `.env` is in `.gitignore`; the repo only has `.env.example` with placeholder values.
- The Android release keystore and its passwords are kept outside the repository and referenced through `key.properties`.

## Containers

- Images built from slim base images, application runs as a non-root user.
- `restart: unless-stopped` and Docker health checks so a crashed service comes back on its own.
- Redis has no published port and is only reachable on the internal Compose network.

## Backups

- Database dump before every release, plus a scheduled daily dump kept for 7 days.
