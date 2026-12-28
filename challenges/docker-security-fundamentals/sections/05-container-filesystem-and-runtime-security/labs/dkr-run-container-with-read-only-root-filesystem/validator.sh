#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-ro-fs 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-ro-fs' is not running."
  exit 1
fi

RO=$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' sec-ro-fs)
if [ "$RO" != "true" ]; then
  echo "FAIL: 'sec-ro-fs' does not have ReadonlyRootfs=true (--read-only)."
  exit 1
fi

if docker exec sec-ro-fs touch /etc/ro-check 2>/dev/null; then
  echo "FAIL: Writing to /etc succeeded; root filesystem is not read-only."
  exit 1
fi

if ! docker exec sec-ro-fs touch /tmp/rw-check 2>/dev/null; then
  echo "FAIL: Writing to /tmp failed; ensure --tmpfs /tmp:rw,noexec,nosuid is configured."
  exit 1
fi

echo "PASS: Container running with --read-only root filesystem and writable /tmp tmpfs."

