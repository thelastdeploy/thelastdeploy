#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/restrict-mgr/tokens.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

OLD=$(grep "^OLD_TOKEN=" "$OUT" | cut -d= -f2 || true)
NEW=$(grep "^NEW_TOKEN=" "$OUT" | cut -d= -f2 || true)
CUR=$(docker swarm join-token -q manager)

if [[ -z "$OLD" || -z "$NEW" || "$OLD" == "$NEW" || "$NEW" != "$CUR" ]]; then
  echo "FAIL: Manager join token was not rotated or does not match current token."
  exit 1
fi

echo "PASS: Swarm manager join token rotated."

