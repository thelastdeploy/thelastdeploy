#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-ro-fs 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-ro-fs' is not running."
  exit 1
fi

if [ "$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' hrd-ro-fs)" != "true" ]; then
  echo "FAIL: 'hrd-ro-fs' does not have ReadonlyRootfs=true."
  exit 1
fi

if docker exec hrd-ro-fs touch /etc/ro-test 2>/dev/null; then
  echo "FAIL: Write to /etc succeeded inside hrd-ro-fs."
  exit 1
fi

echo "PASS: Read-only container filesystem enabled on 'hrd-ro-fs'."

