#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 04-container-logs-and-log-management / dkr-read-container-log-streams
set -euo pipefail

OUT_F="$HOME/insp-labs/stdout.log"
ERR_F="$HOME/insp-labs/stderr.log"

if [ ! -f "$OUT_F" ] || [ "$(tr -d '\r\n' < "$OUT_F" | xargs)" != "stdout-line" ]; then
  echo "FAIL: Expected $OUT_F to contain 'stdout-line'."
  exit 1
fi

if [ ! -f "$ERR_F" ] || [ "$(tr -d '\r\n' < "$ERR_F" | xargs)" != "stderr-line" ]; then
  echo "FAIL: Expected $ERR_F to contain 'stderr-line'."
  exit 1
fi

echo "PASS: Container stdout and stderr streams separated accurately."
exit 0

