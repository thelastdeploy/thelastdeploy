#!/usr/bin/env bash
set -euo pipefail

STATUS=$(docker inspect --format '{{.State.Status}}' rti-mismatch 2>/dev/null || true)
PID=$(docker inspect --format '{{.State.Pid}}' rti-mismatch 2>/dev/null || echo 0)

if [ "$STATUS" != "running" ] || [ "$PID" -le 0 ]; then
  echo "FAIL: Expected rti-mismatch running with Pid > 0, got status=$STATUS pid=$PID."
  exit 1
fi

echo "PASS: Container state transitioned to running with active host PID $PID."

