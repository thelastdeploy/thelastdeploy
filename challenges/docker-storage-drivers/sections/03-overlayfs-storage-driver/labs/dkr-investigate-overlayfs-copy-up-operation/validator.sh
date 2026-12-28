#!/bin/bash
set -euo pipefail

OUT="$HOME/sd-labs/ofs-copyup/copyup.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

docker exec sd-copyup-ctr grep -q "# copyup-test" /etc/services || { echo "FAIL: /etc/services was not modified in sd-copyup-ctr."; exit 1; }
docker diff sd-copyup-ctr | grep -q "/etc/services" || { echo "FAIL: /etc/services not shown in docker diff."; exit 1; }

AFTER_INODE=$(docker exec sd-copyup-ctr stat -c %i /etc/services)
grep -qE "^BEFORE_INODE=[0-9]+$" "$OUT" || { echo "FAIL: BEFORE_INODE missing or non-numeric."; exit 1; }
grep -q "^AFTER_INODE=$AFTER_INODE$" "$OUT" || { echo "FAIL: AFTER_INODE mismatch (expected $AFTER_INODE)."; exit 1; }
grep -q "^DIFF_LOGGED=true$" "$OUT" || { echo "FAIL: DIFF_LOGGED=true missing."; exit 1; }

echo "PASS: OverlayFS copy-up operation investigated."

