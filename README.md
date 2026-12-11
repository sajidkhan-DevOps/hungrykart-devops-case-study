# HungryKart · DevOps Case Study

**HungryKart** is a live food delivery platform: a FastAPI backend, a Next.js admin panel and Flutter apps for customers and sellers, published on the Google Play Store.

I run its deployment and server side end to end. The application code is private, so this repository documents **how the platform is built, shipped and kept secure**, with simplified example configuration files.

> All hostnames, IPs, credentials and business data have been removed or replaced with placeholders.

---

## Architecture

```mermaid
flowchart LR
    subgraph Clients
        C["Customer app<br/>(Flutter)"]
        R["Seller app<br/>(Flutter)"]
        A["Admin panel<br/>(browser)"]
    end

    subgraph Server["Ubuntu server"]
        U["UFW<br/>only 80 / 443 public"]
        N["Nginx<br/>TLS · rate limits · headers"]
        subgraph Compose["Docker Compose"]
            API["backend<br/>FastAPI · SQLAlchemy async"]
            ADM["admin<br/>Next.js"]
            RD["redis"]
        end
    end

    DB[("Supabase<br/>Postgres + PostGIS<br/>(managed, via pooler)")]

    C & R -->|HTTPS| U
    A -->|HTTPS| U
    U --> N
    N -->|/api| API
    N -->|admin host| ADM
    ADM --> API
    API --> RD
    API --> DB
```

| Layer | Stack |
|---|---|
| Backend | FastAPI, SQLAlchemy (async), Redis |
| Database | Managed Supabase Postgres with PostGIS, connected through the pooler |
| Admin panel | Next.js (TypeScript, App Router) |
| Mobile | Flutter apps, signed release builds on Google Play |
| Runtime | Docker Compose (backend, admin, redis) on Ubuntu behind Nginx, UFW firewall |
| Cloud path | Terraform for AKS + ACR, GitHub Actions to build, push and deploy images |

---

## What I own

- **Releases:** backend and admin releases on the production server, and rollbacks. → [docs/release-process.md](docs/release-process.md)
- **Server security:** deploy user, UFW firewall, Nginx rate limiting and security headers, secret handling. → [docs/security-hardening.md](docs/security-hardening.md)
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
    Dev->>S: ssh as deploy user
    S->>GH: git pull
    S->>S: docker compose up -d --build
    S->>S: check containers and logs
    alt release is broken
        S->>S: git checkout <last good commit>
        S->>S: docker compose up -d --build
    end
```

A simplified version of the steps is in [samples/deploy.sh](samples/deploy.sh).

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
  release-process.md      # release and rollback steps
  security-hardening.md   # firewall, rate limits, headers, secrets
  ci-cd.md                # pipeline and Terraform/AKS path
samples/                  # simplified example config
  docker-compose.example.yml
  nginx.example.conf
  deploy.sh
  .github/workflows/build-deploy.example.yml
```

---

**Sajid Khan** · DevOps & Cloud Engineer · [LinkedIn](https://www.linkedin.com/in/sajid-khan-524542396) · [GitHub](https://github.com/sajidkhan-DevOps)
