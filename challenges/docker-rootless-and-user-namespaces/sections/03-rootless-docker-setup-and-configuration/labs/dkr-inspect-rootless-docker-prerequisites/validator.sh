#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/rl-labs/prereqs/prereq-report.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXP_UIDMAP="newuidmap=missing"
command -v newuidmap >/dev/null 2>&1 && EXP_UIDMAP="newuidmap=present"

EXP_SUBUID="subuid=missing"
[ -f /etc/subuid ] && EXP_SUBUID="subuid=present"

if ! grep -qx "$EXP_UIDMAP" "$OUT" || ! grep -qx "$EXP_SUBUID" "$OUT"; then
  echo "FAIL: $OUT must contain '$EXP_UIDMAP' and '$EXP_SUBUID'."
  exit 1
fi

echo "PASS: Rootless Docker host prerequisites checked."

