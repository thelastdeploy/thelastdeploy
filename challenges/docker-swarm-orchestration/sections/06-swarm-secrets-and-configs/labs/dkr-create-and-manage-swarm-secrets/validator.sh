#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/secrets-create/secret.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

docker secret inspect sw_db_pass >/dev/null 2>&1 || { echo "FAIL: Secret sw_db_pass does not exist."; exit 1; }
grep -q "^SECRET_NAME=sw_db_pass$" "$OUT" || { echo "FAIL: SECRET_NAME=sw_db_pass missing"; exit 1; }
grep -q "^VALUE_EXPOSED_IN_INSPECT=false$" "$OUT" || { echo "FAIL: VALUE_EXPOSED_IN_INSPECT=false missing"; exit 1; }

echo "PASS: Swarm secret created and inspected."

