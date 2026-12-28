#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 06-docker-cli-productivity-and-automation / dkr-build-cli-resource-inventory
set -euo pipefail

FILE="$HOME/docker-cli/inventory.json"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

if ! jq empty "$FILE" >/dev/null 2>&1; then
  echo "FAIL: $FILE is not valid JSON."
  exit 1
fi

EXP_R=$(docker ps -q | wc -l | xargs)
EXP_I=$(docker image ls -q | wc -l | xargs)
EXP_V=$(docker volume ls -q | wc -l | xargs)

ACT_R=$(jq -r '.running_containers // empty' "$FILE")
ACT_I=$(jq -r '.images // empty' "$FILE")
ACT_V=$(jq -r '.volumes // empty' "$FILE")

if [ "$ACT_R" != "$EXP_R" ]; then
  echo "FAIL: Expected running_containers=$EXP_R, got '${ACT_R:-<missing>}'."
  exit 1
fi

if [ "$ACT_I" != "$EXP_I" ]; then
  echo "FAIL: Expected images=$EXP_I, got '${ACT_I:-<missing>}'."
  exit 1
fi

if [ "$ACT_V" != "$EXP_V" ]; then
  echo "FAIL: Expected volumes=$EXP_V, got '${ACT_V:-<missing>}'."
  exit 1
fi

echo "PASS: CLI JSON resource inventory verified."
exit 0

