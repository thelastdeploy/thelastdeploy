#!/bin/bash
# validator.sh — docker-compose-networking / 06-compose-networking-diagnostics / dkr-diagnose-compose-service-connectivity
set -euo pipefail

if ! docker compose -p cn-diag-conn exec -T web nc -zv -w 2 db 5432 >/dev/null 2>&1; then
  echo "FAIL: 'web' still cannot reach 'db:5432' in 'cn-diag-conn'."
  exit 1
fi

echo "PASS: Compose service connectivity diagnosed and fixed."
exit 0

