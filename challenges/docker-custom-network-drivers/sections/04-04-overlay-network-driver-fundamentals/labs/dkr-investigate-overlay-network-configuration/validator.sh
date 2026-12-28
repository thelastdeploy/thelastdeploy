#!/bin/bash
# validator.sh — docker-custom-network-drivers / 04-overlay-network-driver-fundamentals / dkr-investigate-overlay-network-configuration
set -euo pipefail

FILE="$HOME/drv-labs/overlay_cfg.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

DRV=$(grep -E '^driver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
SCP=$(grep -E '^scope=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
ATT=$(grep -E '^attachable=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
SUB=$(grep -E '^subnet=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$DRV" != "overlay" ] || [ "$SCP" != "swarm" ] || [ "$ATT" != "true" ] || [ "$SUB" != "10.20.0.0/24" ]; then
  echo "FAIL: Expected driver=overlay, scope=swarm, attachable=true, subnet=10.20.0.0/24 in $FILE."
  exit 1
fi

echo "PASS: Overlay network configuration inspected."
exit 0

