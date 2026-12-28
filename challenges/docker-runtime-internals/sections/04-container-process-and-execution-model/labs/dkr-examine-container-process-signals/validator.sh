#!/usr/bin/env bash
set -euo pipefail

EXIT_CODE=$(docker inspect --format '{{.State.ExitCode}}' rti-sig-trap 2>/dev/null || echo 999)
if [ "$EXIT_CODE" -ne 0 ]; then
  echo "FAIL: Expected ExitCode=0 on rti-sig-trap after graceful SIGTERM, got '$EXIT_CODE'."
  exit 1
fi

if ! docker logs rti-sig-trap 2>&1 | grep -q "CAUGHT_TERM"; then
  echo "FAIL: Expected 'CAUGHT_TERM' in docker logs rti-sig-trap."
  exit 1
fi

echo "PASS: Graceful SIGTERM handling by PID 1 verified."

