#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# Compose needs the same variables to resolve docker-compose.yml (network name, labels).
if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi
export DASHBOARD_AUTH="${DASHBOARD_AUTH:-}"

docker compose down --remove-orphans
