#!/bin/bash
# validator.sh — docker-bridge-networking / 02-default-and-user-defined-bridges / dkr-inspect-default-bridge-network
set -euo pipefail

FILE="$HOME/br-labs/default_bridge.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_DRV=$(docker network inspect bridge --format '{{.Driver}}')
EXP_SUB=$(docker network inspect bridge --format '{{(index .IPAM.Config 0).Subnet}}')
EXP_IF=$(docker network inspect bridge --format '{{index .Options "com.docker.network.bridge.name"}}')

ACT_DRV=$(grep -E '^driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_SUB=$(grep -E '^subnet=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_IF=$(grep -E '^iface=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$ACT_DRV" != "$EXP_DRV" ] || [ "$ACT_SUB" != "$EXP_SUB" ] || [ "$ACT_IF" != "$EXP_IF" ]; then
  echo "FAIL: Expected driver=$EXP_DRV, subnet=$EXP_SUB, iface=$EXP_IF in $FILE."
  exit 1
fi

echo "PASS: Default bridge network properties inspected."
exit 0

