#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/audit/runtime-audit.json"
if [ ! -f "$OUT" ] || ! jq -e '.user=="10001:10001" and .privileged==false and .read_only==true and (.cap_drop | index("ALL") != null)' "$OUT" >/dev/null 2>&1; then
  echo "FAIL: $OUT must contain valid runtime security audit JSON for hrd-audit-app."
  exit 1
fi

echo "PASS: Container runtime security settings audited."

