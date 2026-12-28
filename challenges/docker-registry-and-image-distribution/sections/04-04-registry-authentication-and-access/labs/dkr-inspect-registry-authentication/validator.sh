#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 04-registry-authentication-and-access / dkr-inspect-registry-authentication
set -euo pipefail

FILE="$HOME/reg-labs/auth_registry.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACT=$(tr -d '\r\n' < "$FILE" | xargs)
if [ "$ACT" != "localhost:5001" ]; then
  echo "FAIL: Expected 'localhost:5001' in $FILE, got '$ACT'."
  exit 1
fi

echo "PASS: Registry authentication entry inspected."
exit 0

