#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/sc-labs/pull-digest"
REF=$(tr -d '\r\n' < "$DIR/expected-digest.txt")

if ! docker image inspect "$REF" >/dev/null 2>&1; then
  echo "FAIL: Image '$REF' was not pulled locally."
  exit 1
fi

EXPECTED_ID=$(docker image inspect --format '{{.Id}}' "$REF")
if [ ! -f "$DIR/pulled-id.txt" ] || [ "$(tr -d '\r\n' < "$DIR/pulled-id.txt")" != "$EXPECTED_ID" ]; then
  echo "FAIL: $DIR/pulled-id.txt must contain '$EXPECTED_ID'."
  exit 1
fi

echo "PASS: Image pulled and verified by immutable SHA-256 digest."

