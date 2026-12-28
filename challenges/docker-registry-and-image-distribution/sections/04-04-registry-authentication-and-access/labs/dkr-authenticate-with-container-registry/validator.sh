#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 04-registry-authentication-and-access / dkr-authenticate-with-container-registry
set -euo pipefail

CFG="$HOME/.docker/config.json"
if [ ! -f "$CFG" ] || ! jq -e '.auths | has("localhost:5001")' "$CFG" >/dev/null 2>&1; then
  echo "FAIL: Not logged into localhost:5001 in $CFG."
  exit 1
fi

TAGS_JSON=$(curl -sf -u tlduser:tldpass123 http://localhost:5001/v2/secure/alpine/tags/list || true)
if ! echo "$TAGS_JSON" | jq -e '.tags | index("1.0") != null' >/dev/null 2>&1; then
  echo "FAIL: Tag '1.0' not found in authenticated registry localhost:5001 for 'secure/alpine'."
  exit 1
fi

echo "PASS: Authenticated with localhost:5001 and pushed image."
exit 0

