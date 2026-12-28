#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 04-service-discovery-across-network-memberships / dkr-observe-service-discovery-after-container-recreation
set -euo pipefail

FILE="$HOME/dns-labs/recreate_ips.txt"

if ! docker inspect dns-ephemeral-svc >/dev/null 2>&1 || [ "$(docker inspect dns-ephemeral-svc --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'dns-ephemeral-svc' must exist and be running."
  exit 1
fi

if ! docker exec dns-consumer wget -qO- http://web-svc >/dev/null 2>&1; then
  echo "FAIL: 'dns-consumer' cannot reach 'http://web-svc'."
  exit 1
fi

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP_NEW=$(docker inspect dns-ephemeral-svc --format '{{json .NetworkSettings.Networks}}' | jq -r '.["dns-recreate-net"].IPAddress')
ACT_OLD=$(grep -E '^old_ip=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ACT_NEW=$(grep -E '^new_ip=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ -z "$ACT_OLD" ] || [ "$ACT_NEW" != "$EXP_NEW" ]; then
  echo "FAIL: Expected old_ip and new_ip='$EXP_NEW' in $FILE."
  exit 1
fi

echo "PASS: Service discovery verified after container recreation."
exit 0

