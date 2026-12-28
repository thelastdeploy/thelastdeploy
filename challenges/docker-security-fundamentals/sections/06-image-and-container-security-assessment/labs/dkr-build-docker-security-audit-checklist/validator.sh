#!/usr/bin/env bash
set -euo pipefail

SCRIPT="$HOME/sec-labs/checklist/audit.sh"
if [ ! -x "$SCRIPT" ]; then
  echo "FAIL: $SCRIPT does not exist or is not executable."
  exit 1
fi

if ! "$SCRIPT" sec-pass >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT failed on hardened container 'sec-pass' (expected exit 0)."
  exit 1
fi

if "$SCRIPT" sec-fail >/dev/null 2>&1; then
  echo "FAIL: $SCRIPT exited 0 on unhardened container 'sec-fail' (expected non-zero)."
  exit 1
fi

echo "PASS: Automated security audit checklist script verified."

