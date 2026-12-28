#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 05-compose-profiles-and-optional-services / dkr-run-selective-compose-service-groups
set -euo pipefail

RUNNING=$(docker compose -p ce-sel-prof --profile admin --profile tools ps --services --filter status=running)
for svc in core admin-ui; do
  if ! echo "$RUNNING" | grep -qx "$svc"; then
    echo "FAIL: Service '$svc' must be running."
    exit 1
  fi
done

if echo "$RUNNING" | grep -qx 'seed-job'; then
  echo "FAIL: Service 'seed-job' (tools profile) should NOT be running."
  exit 1
fi

echo "PASS: Selective service group started with --profile admin."
exit 0

