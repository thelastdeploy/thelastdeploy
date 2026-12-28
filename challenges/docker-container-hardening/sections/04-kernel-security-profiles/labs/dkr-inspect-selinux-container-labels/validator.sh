#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/selinux/selinux-status.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

SECOPTS=$(docker info --format '{{.SecurityOptions}}')
EXPECTED="selinux=disabled"
[[ "$SECOPTS" == *"selinux"* ]] && EXPECTED="selinux=enabled"

if [ "$(tr -d '\r\n' < "$OUT")" != "$EXPECTED" ]; then
  echo "FAIL: Expected '$EXPECTED' in $OUT."
  exit 1
fi

echo "PASS: SELinux support and container label status inspected."

