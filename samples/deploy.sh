#!/usr/bin/env bash
# Simplified release script, run on the server as the deploy user.
# Usage: ./deploy.sh            -> deploy latest main
#        ./deploy.sh <commit>   -> roll back to a known good commit
set -euo pipefail

APP_DIR=${APP_DIR:-/srv/app}
cd "$APP_DIR"
log() { echo "[$(date +%T)] $*"; }

log "running commit: $(git rev-parse --short HEAD)"

if [[ $# -ge 1 ]]; then
  log "rolling back to $1"
  git fetch origin
  git checkout "$1"
else
  log "deploying latest main"
  git checkout main
  git pull --ff-only origin main
fi

log "building and starting containers"
docker compose up -d --build

docker compose ps
log "now running: $(git rev-parse --short HEAD)"
log "check logs with: docker compose logs -f --since 5m backend"
