# HungryKart · DevOps Case Study

**HungryKart** is a live food delivery platform: a FastAPI backend, a Next.js admin panel and three Flutter apps for customers, restaurants and delivery partners, published on the Google Play Store.

I run its deployment and server side end to end. The application code is private, so this repository documents **how the platform is built, shipped and kept secure**, with sanitized versions of the real configuration files.

> All hostnames, IPs, credentials and business data have been removed or replaced with placeholders.

---

## Architecture

```mermaid
flowchart LR
    subgraph Clients
        C["Customer app<br/>(Flutter)"]
        R["Restaurant app<br/>(Flutter)"]
        D["Delivery partner app<br/>(Flutter)"]
        A["Admin panel<br/>(browser)"]
    end

    subgraph Server["Ubuntu server"]
        N["Nginx<br/>reverse proxy · TLS"]
        subgraph Compose["Docker Compose"]
            API["backend<br/>FastAPI · SQLAlchemy async"]
            ADM["admin<br/>Next.js"]
            RD["redis"]
        end
    end

    DB[("PostgreSQL")]

    C & R & D -->|HTTPS| N
    A -->|HTTPS| N
    N -->|/api| API
    N -->|admin host| ADM
    ADM --> API
    API --> RD
    API --> DB
```

| Layer | Stack |
|---|---|
| Backend | FastAPI, SQLAlchemy (async), Alembic migrations, PostgreSQL, Redis |
| Admin panel | Next.js (TypeScript, App Router) |
| Mobile | 3 Flutter apps, signed release builds on Google Play |
| Runtime | Docker Compose on Ubuntu behind Nginx with Let's Encrypt TLS |
| Cloud path | Terraform for AKS + ACR, GitHub Actions to build, push and deploy images |

---

## What I own

- **Releases:** every backend and admin release, including database migrations and post-deploy checks. → [docs/release-process.md](docs/release-process.md)
- **Server security:** service user, SSH hardening, firewall, TLS, secret handling. → [docs/security-hardening.md](docs/security-hardening.md)
- **CI/CD:** image build and deploy pipeline, and the Terraform path to AKS. → [docs/ci-cd.md](docs/ci-cd.md)
- **Mobile releases:** signed Android builds for the Flutter apps and Play Store rollouts.
- **Features:** I also build admin features end to end (API, database, UI), for example the pricing engine below.

---

## Release flow

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant GH as GitHub (main)
    participant S as Server
    Dev->>GH: merge PR
    Dev->>S: ssh as deploy user, run deploy.sh
    S->>S: backup database
    S->>GH: git pull (fast-forward only)
    S->>S: docker compose build
    S->>S: alembic upgrade head
    S->>S: docker compose up -d
    S->>S: health check /healthz (retry)
    alt health check fails
        S->>S: restore previous images, alert
    end
```

The real script is summarised in [samples/deploy.sh](samples/deploy.sh).

---

## Example feature: pricing engine

Pricing used to be a single "inflation" value per restaurant, which was hard to reason about. I replaced it with one global configuration that the admin can edit:

| Setting | Applied on |
|---|---|
| Markup % | seller price |
| Product discount % | seller price |
| GST % | price after markup and discount |
| Delivery charge discount % | delivery fee, absorbed by the platform so the delivery partner still gets the full amount |
| Platform charge | fixed amount per order |

Plus distance-based delivery pricing (base fee, free radius, per-km fee) and a cap on how many orders a delivery partner can hold at once. Each setting has its own table, API endpoints with validation, and an admin screen.

---

## Files in this repo

```
docs/
  release-process.md      # step by step release + rollback
  security-hardening.md   # what was done on the server and why
  ci-cd.md                # pipeline and Terraform/AKS path
samples/                  # sanitized versions of real config
  docker-compose.example.yml
  nginx.example.conf
  deploy.sh
  .github/workflows/build-deploy.example.yml
```

---

**Sajid Khan** · DevOps & Cloud Engineer · [LinkedIn](https://www.linkedin.com/in/sajid-khan-524542396) · [GitHub](https://github.com/sajidkhan-DevOps)
