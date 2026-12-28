#!/bin/bash
# validator.sh — docker-engine-architecture / 04-docker-engine-api / dkr-inspect-engine-api-version
set -euo pipefail

FILE="$HOME/docker-arch/api_versions.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VERSION_JSON=$(curl -s --unix-socket /var/run/docker.sock http://localhost/version)
EXPECTED_API=$(echo "$VERSION_JSON" | jq -r '.ApiVersion')
EXPECTED_MIN=$(echo "$VERSION_JSON" | jq -r '.MinAPIVersion')

ACTUAL_API=$(grep -E '^ApiVersion=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACTUAL_MIN=$(grep -E '^MinAPIVersion=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACTUAL_API" != "$EXPECTED_API" ]; then
  echo "FAIL: Expected ApiVersion='$EXPECTED_API', got '${ACTUAL_API:-<missing>}'."
  exit 1
fi

if [ "$ACTUAL_MIN" != "$EXPECTED_MIN" ]; then
  echo "FAIL: Expected MinAPIVersion='$EXPECTED_MIN', got '${ACTUAL_MIN:-<missing>}'."
  exit 1
fi

echo "PASS: Engine API version and MinAPIVersion verified."
exit 0

