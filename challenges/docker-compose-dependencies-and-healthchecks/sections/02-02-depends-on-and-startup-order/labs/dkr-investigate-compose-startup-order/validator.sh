#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 02-depends-on-and-startup-order / dkr-investigate-compose-startup-order
set -euo pipefail

FILE="$HOME/cdh-labs/startup_order.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VAL=$(grep -E '^short_depends_on_waits_for_ready=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$VAL" != "no" ]; then
  echo "FAIL: Expected short_depends_on_waits_for_ready=no in $FILE, got '${VAL:-<missing>}'."
  exit 1
fi

echo "PASS: Startup order vs readiness distinction verified."
exit 0

