#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/log-labs/inspect-drv/driver-info.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

D_DRV=$(docker info --format '{{.LoggingDriver}}')
C_DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-inspect-demo)

if ! grep -qx "daemon=$D_DRV" "$OUT" || ! grep -qx "container=$C_DRV" "$OUT"; then
  echo "FAIL: Expected 'daemon=$D_DRV' and 'container=$C_DRV' in $OUT."
  exit 1
fi

echo "PASS: Daemon and container logging drivers inspected."

