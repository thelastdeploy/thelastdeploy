#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/prom-query/up.json"
if [ ! -f "$OUT" ] || ! jq -e '.status=="success" and (.data.result | length >= 1)' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain a successful Prometheus /api/v1/query response for 'up'."
  exit 1
fi

echo "PASS: Prometheus PromQL query executed and saved."

