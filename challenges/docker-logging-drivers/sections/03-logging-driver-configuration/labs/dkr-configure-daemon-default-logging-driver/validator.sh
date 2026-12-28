#!/usr/bin/env bash
set -euo pipefail

CFG="$HOME/log-labs/daemon-cfg/daemon.json"
if [ ! -f "$CFG" ]; then
  echo "FAIL: $CFG does not exist."
  exit 1
fi

if ! jq -e '.["log-driver"]=="local" and .["log-opts"]["max-size"]=="10m" and .["log-opts"]["max-file"]=="3"' "$CFG" >/dev/null 2>&1; then
  echo "FAIL: $CFG does not match required log-driver=local and log-opts (max-size=10m, max-file=3)."
  exit 1
fi

echo "PASS: Staged daemon.json default logging driver configured."

