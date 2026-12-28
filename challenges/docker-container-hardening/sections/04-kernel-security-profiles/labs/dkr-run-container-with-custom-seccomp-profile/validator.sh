#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-seccomp-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-seccomp-app' is not running."
  exit 1
fi

if docker exec hrd-seccomp-app chmod 755 /tmp 2>/dev/null; then
  echo "FAIL: chmod succeeded inside hrd-seccomp-app; custom Seccomp profile is not enforced."
  exit 1
fi

echo "PASS: Custom Seccomp profile active and blocking chmod syscalls."

