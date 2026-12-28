#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 03-filtering-docker-resource-output / dkr-filter-docker-resources-by-label
set -euo pipefail

C_FILE="$HOME/docker-cli/prod_containers.txt"
V_FILE="$HOME/docker-cli/prod_volumes.txt"

if [ ! -f "$C_FILE" ] || [ ! -f "$V_FILE" ]; then
  echo "FAIL: Missing prod_containers.txt or prod_volumes.txt."
  exit 1
fi

EXP_C=$(docker ps -a --filter label=env=prod --format '{{.Names}}' | sort)
EXP_V=$(docker volume ls --filter label=env=prod --format '{{.Name}}' | sort)

ACT_C=$(tr -d '\r' < "$C_FILE" | sed '/^$/d' | sort)
ACT_V=$(tr -d '\r' < "$V_FILE" | sed '/^$/d' | sort)

if [ "$ACT_C" != "$EXP_C" ]; then
  echo "FAIL: prod_containers.txt mismatch."
  exit 1
fi

if [ "$ACT_V" != "$EXP_V" ]; then
  echo "FAIL: prod_volumes.txt mismatch."
  exit 1
fi

echo "PASS: Containers and volumes filtered by label accurately."
exit 0

