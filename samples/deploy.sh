#!/usr/bin/env bash
# Sanitized version of the release script run on the server as the deploy user.
set -euo pipefail

APP_DIR=/srv/app
BACKUP_DIR=/srv/backups
HEALTH_URL=http://127.0.0.1:8000/healthz
STAMP=$(date +%Y%m%d-%H%M%S)

cd "$APP_DIR"
log() { echo "[$(date +%T)] $*"; }

log "1/6 backing up database"
set -a; source .env; set +a
pg_dump "$DATABASE_URL" --format=custom --file="$BACKUP_DIR/db-$STAMP.dump"

log "2/6 tagging current images for rollback"
for svc in backend admin; do
  docker image tag "app-$svc:latest" "app-$svc:rollback" 2>/dev/null || true
done

log "3/6 pulling code"
git fetch origin main
git pull --ff-only origin main

log "4/6 building images"
docker compose build backend admin

log "5/6 running migrations"
docker compose run --rm backend alembic upgrade head

log "6/6 starting new containers"
docker compose up -d --remove-orphans

log "health check"
for i in $(seq 1 12); do
  if curl -fsS "$HEALTH_URL" >/dev/null; then
    log "release OK ($(git rev-parse --short HEAD))"
    exit 0
  fi
  sleep 5
done

log "health check FAILED, rolling back"
for svc in backend admin; do
  docker image tag "app-$svc:rollback" "app-$svc:latest" 2>/dev/null || true
done
docker compose up -d
exit 1
