#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/hc-hist/history.json"
if [ ! -f "$OUT" ] || ! jq -e 'length >= 1 and .[0].ExitCode == 0' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid State.Health.Log JSON with at least 1 probe entry."
  exit 1
fi

echo "PASS: Container healthcheck probe history exported."

