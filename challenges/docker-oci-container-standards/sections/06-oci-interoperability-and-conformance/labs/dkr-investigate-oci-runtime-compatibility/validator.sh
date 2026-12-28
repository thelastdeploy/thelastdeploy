#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/oci-labs/rt-compat/compat.txt"
SPEC=$(runc --version | grep '^spec:' | tr -d '\r')
RT="default_runtime=$(docker info --format '{{.DefaultRuntime}}')"

if [ ! -f "$OUT" ] || ! grep -qx "$SPEC" "$OUT" || ! grep -qx "$RT" "$OUT"; then
  echo "FAIL: $OUT must contain '$SPEC' and '$RT'."
  exit 1
fi

echo "PASS: OCI runtime spec compatibility inspected and recorded."

