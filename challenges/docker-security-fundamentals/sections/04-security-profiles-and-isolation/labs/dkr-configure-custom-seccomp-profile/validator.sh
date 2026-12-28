#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-custom-seccomp 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-custom-seccomp' is not running."
  exit 1
fi

if docker exec sec-custom-seccomp mkdir /tmp/seccomp-test-dir 2>/dev/null; then
  echo "FAIL: mkdir succeeded inside 'sec-custom-seccomp'; custom Seccomp profile is not applied."
  exit 1
fi

echo "PASS: Custom Seccomp profile active and blocking mkdir/mkdirat."

