#!/bin/bash
set -euo pipefail

JSON_FILE="$HOME/sd-labs/ofs-dirs/graph-data.json"
MNT_FILE="$HOME/sd-labs/ofs-dirs/mount.txt"
if [[ ! -f "$JSON_FILE" || ! -f "$MNT_FILE" ]]; then
  echo "FAIL: Missing $JSON_FILE or $MNT_FILE."
  exit 1
fi

python3 -c "import json; d = json.load(open('$JSON_FILE')); assert d is None or isinstance(d, dict)" || {
  echo "FAIL: $JSON_FILE is not valid JSON."
  exit 1
}
grep -q " / " "$MNT_FILE" || { echo "FAIL: $MNT_FILE does not contain root mount line."; exit 1; }

echo "PASS: OverlayFS layer directories and mount metadata examined."

