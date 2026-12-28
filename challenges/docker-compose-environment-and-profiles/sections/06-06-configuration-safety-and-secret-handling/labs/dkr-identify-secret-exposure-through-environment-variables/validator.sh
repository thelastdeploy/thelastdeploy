#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 06-configuration-safety-and-secret-handling / dkr-identify-secret-exposure-through-environment-variables
set -euo pipefail

FILE="$HOME/ce-labs/exposure_audit.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

VIS=$(grep -E '^visible_in_docker_inspect=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
KEY=$(grep -E '^exposed_key=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$VIS" != "yes" ] || [ "$KEY" != "DB_PASS" ]; then
  echo "FAIL: Expected visible_in_docker_inspect=yes and exposed_key=DB_PASS in $FILE."
  exit 1
fi

echo "PASS: Secret exposure via environment variables audited."
exit 0

