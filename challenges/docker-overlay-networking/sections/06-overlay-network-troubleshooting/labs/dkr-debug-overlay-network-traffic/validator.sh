#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/debug-traffic/traffic.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

TARGET_IP=$(docker inspect -f '{{with index .NetworkSettings.Networks "on-dbg-net"}}{{.IPAddress}}{{end}}' on-dbg-b)
grep -q "^PING_SUCCESS=true$" "$OUT" || { echo "FAIL: PING_SUCCESS=true missing"; exit 1; }
grep -q "^TARGET_IP=$TARGET_IP$" "$OUT" || { echo "FAIL: TARGET_IP mismatch (expected $TARGET_IP)"; exit 1; }

echo "PASS: Overlay network traffic debugged."

