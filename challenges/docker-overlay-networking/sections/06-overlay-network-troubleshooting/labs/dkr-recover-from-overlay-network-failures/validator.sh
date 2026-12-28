#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/recover/status.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

ATT=$(docker network inspect -f '{{.Attachable}}' on-rec-net 2>/dev/null || true)
IP=$(docker inspect -f '{{with index .NetworkSettings.Networks "on-rec-net"}}{{.IPAddress}}{{end}}' on-rec-ctr 2>/dev/null || true)
if [[ "$ATT" != "true" || -z "$IP" ]]; then
  echo "FAIL: on-rec-net must be attachable and on-rec-ctr must be connected."
  exit 1
fi

grep -q "^RECOVERED=true$" "$OUT" || { echo "FAIL: RECOVERED=true missing"; exit 1; }
grep -q "^ATTACHABLE=true$" "$OUT" || { echo "FAIL: ATTACHABLE=true missing"; exit 1; }

echo "PASS: Recovered from non-attachable overlay network failure."

