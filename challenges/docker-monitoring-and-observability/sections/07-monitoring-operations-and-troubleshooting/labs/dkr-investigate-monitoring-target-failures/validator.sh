#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/obs-labs/target-fail"
if [ ! -f "$DIR/targets.json" ] || ! jq -e '.status=="success"' "$DIR/targets.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/targets.json missing or invalid."
  exit 1
fi

if [ ! -f "$DIR/failing-job.txt" ] || [ "$(tr -d '\r\n' < "$DIR/failing-job.txt")" != "broken_service" ]; then
  echo "FAIL: $DIR/failing-job.txt must contain 'broken_service'."
  exit 1
fi

echo "PASS: Failing Prometheus scrape target identified."

