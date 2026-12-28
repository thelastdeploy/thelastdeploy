#!/bin/bash
# validator.sh — docker-engine-architecture / 02-docker-client-server-architecture / dkr-compare-client-and-server-info
set -euo pipefail

FILE="$HOME/docker-arch/engine_info.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXPECTED_DRIVER=$(docker info --format '{{.Driver}}')
EXPECTED_CGROUP=$(docker info --format '{{.CgroupDriver}}')
EXPECTED_RUNTIME=$(docker info --format '{{.DefaultRuntime}}')

ACTUAL_DRIVER=$(grep -E '^driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_CGROUP=$(grep -E '^cgroup=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_RUNTIME=$(grep -E '^runtime=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_DRIVER" != "$EXPECTED_DRIVER" ]; then
  echo "FAIL: Expected driver='$EXPECTED_DRIVER', got '${ACTUAL_DRIVER:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_CGROUP" != "$EXPECTED_CGROUP" ]; then
  echo "FAIL: Expected cgroup='$EXPECTED_CGROUP', got '${ACTUAL_CGROUP:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_RUNTIME" != "$EXPECTED_RUNTIME" ]; then
  echo "FAIL: Expected runtime='$EXPECTED_RUNTIME', got '${ACTUAL_RUNTIME:-<missing>}'."
  exit 1
fi

echo "PASS: Engine storage driver, cgroup driver, and runtime verified."
exit 0

