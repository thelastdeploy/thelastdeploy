#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/membership/node.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

NID=$(docker node inspect self -f '{{.ID}}')
HOST=$(docker node inspect self -f '{{.Description.Hostname}}')
ROLE=$(docker node inspect self -f '{{.Spec.Role}}')
AVAIL=$(docker node inspect self -f '{{.Spec.Availability}}')

grep -q "^NODE_ID=$NID$" "$OUT" || { echo "FAIL: NODE_ID mismatch"; exit 1; }
grep -q "^HOSTNAME=$HOST$" "$OUT" || { echo "FAIL: HOSTNAME mismatch"; exit 1; }
grep -q "^ROLE=$ROLE$" "$OUT" || { echo "FAIL: ROLE mismatch"; exit 1; }
grep -q "^AVAILABILITY=$AVAIL$" "$OUT" || { echo "FAIL: AVAILABILITY mismatch"; exit 1; }

echo "PASS: Swarm node membership inspected."

