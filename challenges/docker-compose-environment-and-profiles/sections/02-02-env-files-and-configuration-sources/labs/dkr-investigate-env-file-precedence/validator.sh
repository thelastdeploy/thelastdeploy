#!/bin/bash
# validator.sh — docker-compose-environment-and-profiles / 02-env-files-and-configuration-sources / dkr-investigate-env-file-precedence
set -euo pipefail

FILE="$HOME/ce-labs/prec_report.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

SH=$(grep -E '^shell_overrides_dotenv=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
MD=$(grep -E '^resolved_mode=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$SH" != "yes" ] || [ "$MD" != "from_shell" ]; then
  echo "FAIL: Expected shell_overrides_dotenv=yes and resolved_mode=from_shell in $FILE."
  exit 1
fi

echo "PASS: Env file precedence verified."
exit 0

