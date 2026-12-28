#!/bin/bash
set -euo pipefail

DIFF_FILE="$HOME/sd-labs/ofs-whiteout/diff.txt"
if [[ ! -f "$DIFF_FILE" ]]; then
  echo "FAIL: $DIFF_FILE does not exist."
  exit 1
fi

if docker exec sd-whiteout-ctr test -e /etc/motd 2>/dev/null; then
  echo "FAIL: /etc/motd still exists in sd-whiteout-ctr."
  exit 1
fi

docker diff sd-whiteout-ctr | grep -q "^D /etc/motd$" || { echo "FAIL: D /etc/motd not found in docker diff."; exit 1; }
grep -q "^D /etc/motd$" "$DIFF_FILE" || { echo "FAIL: D /etc/motd not recorded in $DIFF_FILE."; exit 1; }

echo "PASS: OverlayFS whiteout behavior verified."

