#!/usr/bin/env bash
set -euo pipefail

CFG="$HOME/rl-labs/rootless-cfg/.config/docker/daemon.json"
if [ ! -f "$CFG" ]; then
  echo "FAIL: $CFG does not exist."
  exit 1
fi

SD=$(jq -r '.["storage-driver"] // empty' "$CFG" 2>/dev/null || true)
LD=$(jq -r '.["log-driver"] // empty' "$CFG" 2>/dev/null || true)
DR=$(jq -r '.["data-root"] // empty' "$CFG" 2>/dev/null || true)

if [ "$SD" != "overlay2" ] || [ "$LD" != "json-file" ] || [ "$DR" != "/home/dev/.local/share/docker" ]; then
  echo "FAIL: Expected storage-driver=overlay2, log-driver=json-file, data-root=/home/dev/.local/share/docker; got '$SD' / '$LD' / '$DR'."
  exit 1
fi

echo "PASS: Staged rootless daemon.json configured."

