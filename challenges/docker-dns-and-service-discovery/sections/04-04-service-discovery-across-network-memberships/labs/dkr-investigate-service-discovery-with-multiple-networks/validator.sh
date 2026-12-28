#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 04-service-discovery-across-network-memberships / dkr-investigate-service-discovery-with-multiple-networks
set -euo pipefail

FILE="$HOME/dns-labs/multi_net.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

GW=$(grep -E '^gateway_sees_both=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
S1=$(grep -E '^svc1_sees_svc2=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$GW" != "yes" ] || [ "$S1" != "no" ]; then
  echo "FAIL: Expected gateway_sees_both=yes and svc1_sees_svc2=no in $FILE."
  exit 1
fi

echo "PASS: Multi-network service discovery behavior verified."
exit 0

