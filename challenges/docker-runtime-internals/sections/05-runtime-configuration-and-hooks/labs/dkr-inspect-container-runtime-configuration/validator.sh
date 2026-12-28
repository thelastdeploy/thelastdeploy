#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/rti-labs/rt-cfg"
if [ ! -f "$DIR/hostconfig.json" ] || ! jq -e '.Runtime' "$DIR/hostconfig.json" >/dev/null 2>&1; then
  echo "FAIL: $DIR/hostconfig.json missing or invalid."
  exit 1
fi

RT=$(docker inspect --format '{{.HostConfig.Runtime}}' rti-cfg-demo)
if [ ! -f "$DIR/summary.txt" ] || [ "$(tr -d '\r\n' < "$DIR/summary.txt")" != "runtime=$RT" ]; then
  echo "FAIL: Expected 'runtime=$RT' in $DIR/summary.txt."
  exit 1
fi

echo "PASS: Container HostConfig runtime configuration inspected."

