#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 01-compose-variable-interpolation / dkr-investigate-unset-compose-variables
set -euo pipefail

FILE="$HOME/ce-labs/unset_report.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

REQ=$(grep -E '^required_syntax_fails_when_unset=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
OPT=$(grep -E '^optional_unset_empty=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$REQ" != "yes" ] || [ "$OPT" != "yes" ]; then
  echo "FAIL: Expected required_syntax_fails_when_unset=yes and optional_unset_empty=yes in $FILE."
  exit 1
fi

echo "PASS: Unset variable behavior investigated."
exit 0

