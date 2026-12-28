#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 04-formatting-and-customizing-output / dkr-extract-container-inspection-fields
set -euo pipefail

FILE="$HOME/docker-cli/inspect_fields.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_IP=$(docker inspect cli-inspect-target --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}')
EXP_RESTARTS=$(docker inspect cli-inspect-target --format '{{.RestartCount}}')
EXP_TIER=$(docker inspect cli-inspect-target --format '{{index .Config.Labels "tier"}}')

ACT_IP=$(grep -E '^ip=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_RESTARTS=$(grep -E '^restarts=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_TIER=$(grep -E '^tier=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_IP" != "$EXP_IP" ]; then
  echo "FAIL: Expected ip='$EXP_IP', got '${ACT_IP:-<missing>}'."
  exit 1
fi

if [ "$ACT_RESTARTS" != "$EXP_RESTARTS" ]; then
  echo "FAIL: Expected restarts='$EXP_RESTARTS', got '${ACT_RESTARTS:-<missing>}'."
  exit 1
fi

if [ "$ACT_TIER" != "$EXP_TIER" ]; then
  echo "FAIL: Expected tier='$EXP_TIER', got '${ACT_TIER:-<missing>}'."
  exit 1
fi

echo "PASS: Container inspection fields extracted accurately."
exit 0

