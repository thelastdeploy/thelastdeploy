#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/cpd-labs/capstone"
cd "$DIR"

if [ ! -f "$DIR/compose.prod.yaml" ]; then
  echo "FAIL: compose.prod.yaml not found."
  exit 1
fi

BACKEND_CID=$(docker compose -f compose.yaml -f compose.prod.yaml ps -q backend 2>/dev/null || true)
EDGE_CID=$(docker compose -f compose.yaml -f compose.prod.yaml ps -q edge 2>/dev/null || true)
if [ -z "$BACKEND_CID" ] || [ -z "$EDGE_CID" ]; then
  echo "FAIL: Both 'backend' and 'edge' must be running."
  exit 1
fi

if ! docker exec "$BACKEND_CID" test -s /run/secrets/signing_key 2>/dev/null; then
  echo "FAIL: /run/secrets/signing_key not mounted in 'backend'."
  exit 1
fi

B_NET=$(docker inspect --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}' "$BACKEND_CID" | awk '{print $1}')
B_NET_COUNT=$(docker inspect --format '{{len .NetworkSettings.Networks}}' "$BACKEND_CID")
if [ "$B_NET_COUNT" -ne 1 ] || [ "$(docker network inspect --format '{{.Internal}}' "$B_NET" 2>/dev/null)" != "true" ]; then
  echo "FAIL: 'backend' must be attached solely to an internal: true network."
  exit 1
fi

RESP=$(curl -fsS http://localhost:8107/ 2>/dev/null | tr -d '\r\n' || true)
if [ "$RESP" != "capstone-prod-v1" ]; then
  echo "FAIL: Expected 'capstone-prod-v1' from http://localhost:8107/, got '$RESP'."
  exit 1
fi

echo "PASS: Capstone production Compose application deployed and verified."

