#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/linux-rt/namespaces.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

for ns in pid network ipc uts mount; do
  if ! grep -qx "$ns" "$OUT"; then
    echo "FAIL: Missing namespace '$ns' in $OUT."
    exit 1
  fi
done

echo "PASS: OCI Linux namespaces mapped."

