#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/hc-unhealthy/failing-output.txt"
if [ ! -f "$OUT" ] || ! grep -q "NOT_READY" "$OUT"; then
  echo "FAIL: $OUT must record the failing healthcheck output ('NOT_READY')."
  exit 1
fi

STATUS=$(docker inspect --format '{{.State.Health.Status}}' obs-hc-unhealthy 2>/dev/null || true)
if [ "$STATUS" != "healthy" ]; then
  echo "FAIL: Expected obs-hc-unhealthy to recover to 'healthy', got '$STATUS'."
  exit 1
fi

echo "PASS: Unhealthy container diagnosed and recovered to healthy."

