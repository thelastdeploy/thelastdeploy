#!/bin/bash
# validator.sh — docker-compose-files-and-overrides / 03-compose-configuration-validation-and-rendering / dkr-validate-compose-configuration
set -euo pipefail

FILE="$HOME/cmp-labs/services.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker compose -f "$HOME/cmp-labs/validate/compose.yaml" config --services | sort)
ACT=$(tr -d '\r' < "$FILE" | sed '/^$/d' | sort)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: services.txt does not match 'docker compose config --services'."
  exit 1
fi

echo "PASS: Compose configuration validated and services listed."
exit 0

