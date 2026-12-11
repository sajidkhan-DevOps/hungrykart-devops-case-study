# Release process

Releases are run by a dedicated `deploy` user on the server. Nobody deploys as root.

## Before the release

1. The change is merged to `main` through a pull request.
2. If the change has a database migration, the Alembic revision is reviewed: does it lock a big table? Can it be reversed?
3. Mobile apps are checked against the API change: old app versions on users' phones must keep working, so endpoints are changed in a backward-compatible way first.

## Release

```bash
ssh deploy@<server>
cd /srv/hungrykart
./deploy.sh
```

What the script does:

| Step | Why |
|---|---|
| `pg_dump` to a timestamped file | a restore point before the schema changes |
| `git pull --ff-only` | refuses to deploy if the server copy has diverged |
| `docker compose build` | builds new images while the old containers keep serving |
| `alembic upgrade head` | runs migrations in a one-off container |
| `docker compose up -d` | swaps containers; Nginx keeps accepting connections |
| health check loop | `/healthz` must return 200 within 60 seconds |

## If something goes wrong

- **Health check fails:** the script re-tags and starts the previous images and exits non-zero.
- **Bad migration:** `alembic downgrade -1`, or restore from the `pg_dump` taken at the start.
- **Logs:** `docker compose logs -f backend --since 10m`.

## After the release

- Watch error logs for a few minutes.
- Place a test order through the customer app on the live system.
