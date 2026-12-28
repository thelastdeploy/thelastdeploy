#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/sec-labs/daemon-access/daemon-report.txt"
if [ ! -f "$OUT" ] || [ ! -s "$OUT" ]; then
  echo "FAIL: $OUT does not exist or is empty."
  exit 1
fi

if ! grep -qE "seccomp|rootless|apparmor|cgroupns" "$OUT"; then
  echo "FAIL: $OUT does not contain SecurityOptions output from docker info."
  exit 1
fi

echo "PASS: Docker daemon security options inspected and recorded."

