#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rti-labs/hooks/hook-report.txt"
if [ ! -f "$OUT" ] || ! grep -qx "createRuntime=/usr/local/bin/net-setup-hook" "$OUT" || ! grep -qx "poststop=/usr/local/bin/cleanup-hook" "$OUT"; then
  echo "FAIL: $OUT must contain 'createRuntime=/usr/local/bin/net-setup-hook' and 'poststop=/usr/local/bin/cleanup-hook'."
  exit 1
fi

echo "PASS: OCI runtime lifecycle hooks inspected."

