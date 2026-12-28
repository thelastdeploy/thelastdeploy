#!/bin/bash
set -euo pipefail

DIFF_FILE="$HOME/sd-labs/cow/diff.txt"
STATUS_FILE="$HOME/sd-labs/cow/status.txt"
if [[ ! -f "$DIFF_FILE" || ! -f "$STATUS_FILE" ]]; then
  echo "FAIL: Missing $DIFF_FILE or $STATUS_FILE."
  exit 1
fi

docker exec sd-cow-a grep -q "# cow-modified" /etc/profile || { echo "FAIL: /etc/profile in sd-cow-a was not modified."; exit 1; }
if docker exec sd-cow-b grep -q "# cow-modified" /etc/profile 2>/dev/null; then
  echo "FAIL: sd-cow-b should not see modifications from sd-cow-a."
  exit 1
fi

grep -q "/etc/profile" "$DIFF_FILE" || { echo "FAIL: $DIFF_FILE does not list /etc/profile."; exit 1; }
grep -q "^ISOLATED=true$" "$STATUS_FILE" || { echo "FAIL: ISOLATED=true missing in $STATUS_FILE."; exit 1; }

echo "PASS: Copy-on-write isolation verified."

