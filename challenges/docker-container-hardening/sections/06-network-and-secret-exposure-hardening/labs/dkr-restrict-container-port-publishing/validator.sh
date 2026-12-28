#!/usr/bin/env bash
set -euo pipefail

BIND=$(docker port hrd-port-app 80 2>/dev/null | head -n1 || true)
if [ "$BIND" != "127.0.0.1:8130" ]; then
  echo "FAIL: Expected port 80 bound to '127.0.0.1:8130', got '$BIND'."
  exit 1
fi

echo "PASS: Container port publishing restricted to 127.0.0.1:8130."

