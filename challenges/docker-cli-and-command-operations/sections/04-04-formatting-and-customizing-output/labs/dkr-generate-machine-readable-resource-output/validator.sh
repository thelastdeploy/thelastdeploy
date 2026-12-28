#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 04-formatting-and-customizing-output / dkr-generate-machine-readable-resource-output
set -euo pipefail

FILE="$HOME/docker-cli/container.json"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! jq empty "$FILE" >/dev/null 2>&1; then
  echo "FAIL: $FILE is not valid JSON."
  exit 1
fi

NAME=$(jq -r '.Names // empty' "$FILE")
STATE=$(jq -r '.State // empty' "$FILE")

if [ "$NAME" != "cli-json-target" ]; then
  echo "FAIL: Expected .Names=='cli-json-target', got '${NAME:-<missing>}'."
  exit 1
fi

if [ "$STATE" != "running" ]; then
  echo "FAIL: Expected .State=='running', got '${STATE:-<missing>}'."
  exit 1
fi

echo "PASS: Machine-readable JSON output verified."
exit 0

