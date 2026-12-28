#!/usr/bin/env bash
set -euo pipefail

SCRIPT="$HOME/hrd-labs/pol-val/validate-hardening.sh"
if [ ! -x "$SCRIPT" ]; then
  echo "FAIL: $SCRIPT does not exist or is not executable."
  exit 1
fi

if ! "$SCRIPT" hrd-pol-pass >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT rejected compliant container 'hrd-pol-pass'."
  exit 1
fi

if "$SCRIPT" hrd-pol-fail >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT passed non-compliant container 'hrd-pol-fail'."
  exit 1
fi

echo "PASS: Container hardening policy validator verified."

