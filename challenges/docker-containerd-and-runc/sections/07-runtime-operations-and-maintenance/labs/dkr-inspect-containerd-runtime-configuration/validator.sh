#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/cr-labs/ctrd-cfg/config.toml"
if [ ! -f "$OUT" ] || ! grep -q "version =" "$OUT"; then
  echo "FAIL: $OUT must contain containerd config dump output."
  exit 1
fi

echo "PASS: containerd runtime configuration dumped and inspected."

