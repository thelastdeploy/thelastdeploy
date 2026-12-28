#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/hrd-labs/apparmor/status.txt"
if [ ! -f "$OUT" ]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

SECOPTS=$(docker info --format '{{.SecurityOptions}}')
if [[ "$SECOPTS" == *"apparmor"* ]]; then
  if [ "$(docker inspect --format '{{.AppArmorProfile}}' hrd-aa-app 2>/dev/null || true)" != "docker-default" ]; then
    echo "FAIL: AppArmor is supported; start hrd-aa-app with --security-opt apparmor=docker-default."
    exit 1
  fi
  echo "PASS: AppArmor profile docker-default active on hrd-aa-app."
else
  if [ "$(tr -d '\r\n' < "$OUT")" != "apparmor=unsupported" ]; then
    echo "FAIL: AppArmor is unsupported here; expected 'apparmor=unsupported' in $OUT."
    exit 1
  fi
  echo "PASS: AppArmor unavailability detected and recorded cleanly."
fi

