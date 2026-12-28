#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/obs-labs/stack-recover/recovered.json"
if [ ! -f "$OUT" ] || ! jq -e '.data.result[] | select(.metric.job=="app_metrics" and .value[1]=="1")' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT does not show app_metrics up == 1."
  exit 1
fi

echo "PASS: Monitoring stack recovered and app_metrics reporting up == 1."

