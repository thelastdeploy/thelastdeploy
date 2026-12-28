#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 05-compose-profiles-and-optional-services / dkr-activate-compose-profiles
set -euo pipefail

RUNNING=$(docker compose -p ce-act-prof --profile monitoring ps --services --filter status=running)
for svc in api metrics; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' is not running in 'ce-act-prof'."
    exit 1
  fi
done

echo "PASS: Monitoring profile activated alongside default services."
exit 0

