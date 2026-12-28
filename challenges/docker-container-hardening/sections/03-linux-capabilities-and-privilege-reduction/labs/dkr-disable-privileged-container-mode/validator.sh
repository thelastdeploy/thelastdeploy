#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-unpriv-fix 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-unpriv-fix' is not running."
  exit 1
fi

PRIV=$(docker inspect --format '{{.HostConfig.Privileged}}' hrd-unpriv-fix)
DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' hrd-unpriv-fix)
if [ "$PRIV" = "true" ] || [[ "$DROP" != *"ALL"* ]]; then
  echo "FAIL: 'hrd-unpriv-fix' must have Privileged=false and CapDrop=[ALL]."
  exit 1
fi

echo "PASS: Privileged mode disabled and capabilities dropped on 'hrd-unpriv-fix'."

