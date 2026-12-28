#!/usr/bin/env bash
set -euo pipefail

REPORT="$HOME/bx-labs/drivers/driver-report.txt"
if [ ! -f "$REPORT" ]; then
  echo "FAIL: $REPORT does not exist."
  exit 1
fi

if ! grep -q "^default=docker$" "$REPORT" || ! grep -q "^mp-inspect-builder=docker-container$" "$REPORT"; then
  echo "FAIL: $REPORT must contain 'default=docker' and 'mp-inspect-builder=docker-container'."
  exit 1
fi

echo "PASS: Buildx builder drivers inspected and recorded."

