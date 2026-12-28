#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 04-registry-authentication-and-access / dkr-configure-private-registry-access
set -euo pipefail

if ! docker image inspect localhost:5001/private/tool:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'localhost:5001/private/tool:1.0' was not pulled locally."
  exit 1
fi

CFG="$HOME/.docker/config.json"
if [ -f "$CFG" ] && jq -e '.auths | has("localhost:5001")' "$CFG" >/dev/null 2>&1; then
  echo "FAIL: Credentials for localhost:5001 are still stored in $CFG (run 'docker logout localhost:5001')."
  exit 1
fi

echo "PASS: Private image pulled and registry session logged out cleanly."
exit 0

