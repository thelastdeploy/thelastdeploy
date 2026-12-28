#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 02-working-with-docker-resource-commands / dkr-inspect-docker-resource-commands
set -euo pipefail

FILE="$HOME/docker-cli/resource_counts.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_C=$(docker container ls -aq | wc -l | xargs)
EXP_I=$(docker image ls -q | wc -l | xargs)
EXP_N=$(docker network ls -q | wc -l | xargs)

ACT_C=$(grep -E '^containers=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_I=$(grep -E '^images=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_N=$(grep -E '^networks=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_C" != "$EXP_C" ]; then
  echo "FAIL: Expected containers='$EXP_C', got '${ACT_C:-<missing>}'."
  exit 1
fi

if [ "$ACT_I" != "$EXP_I" ]; then
  echo "FAIL: Expected images='$EXP_I', got '${ACT_I:-<missing>}'."
  exit 1
fi

if [ "$ACT_N" != "$EXP_N" ]; then
  echo "FAIL: Expected networks='$EXP_N', got '${ACT_N:-<missing>}'."
  exit 1
fi

echo "PASS: Docker resource counts verified."
exit 0

