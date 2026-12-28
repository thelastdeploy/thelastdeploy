#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/bkp-verify/result.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

grep -q "^VALID_BACKUP=backup-good.tar.gz$" "$OUT" || { echo "FAIL: VALID_BACKUP=backup-good.tar.gz missing"; exit 1; }
grep -q "^CORRUPT_BACKUP=backup-corrupt.tar.gz$" "$OUT" || { echo "FAIL: CORRUPT_BACKUP=backup-corrupt.tar.gz missing"; exit 1; }

echo "PASS: Swarm backup integrity validated."

