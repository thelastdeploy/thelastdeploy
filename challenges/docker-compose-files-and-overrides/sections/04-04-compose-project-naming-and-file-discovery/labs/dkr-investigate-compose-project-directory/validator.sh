#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 04-compose-project-naming-and-file-discovery / dkr-investigate-compose-project-directory
set -euo pipefail

FILE="$HOME/cmp-labs/projdir_rendered.json"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! jq empty "$FILE" >/dev/null 2>&1; then
  echo "FAIL: $FILE is not valid JSON."
  exit 1
fi

PNAME=$(jq -r '.name // empty' "$FILE")
if [ "$PNAME" != "projdir" ]; then
  echo "FAIL: Expected project name 'projdir' (from --project-directory .), got '${PNAME:-<missing>}'."
  exit 1
fi

echo "PASS: Compose --project-directory resolution verified."
exit 0

