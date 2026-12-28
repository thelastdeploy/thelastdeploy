#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/audit-userns/isolation-audit.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXPECTED=$(docker inspect --format 'user={{.Config.User}} userns={{.HostConfig.UsernsMode}}' rl-audit-ctr)
ACTUAL=$(tr -d '\r\n' < "$OUT")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT, got '$ACTUAL'."
  exit 1
fi

echo "PASS: Container user and userns mode audited."

