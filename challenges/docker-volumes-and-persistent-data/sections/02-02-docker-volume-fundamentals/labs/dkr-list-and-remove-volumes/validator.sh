#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 02-docker-volume-fundamentals / dkr-list-and-remove-volumes
set -euo pipefail

if ! docker volume inspect vol-keep-me >/dev/null 2>&1; then
  echo "FAIL: Active volume 'vol-keep-me' was removed."
  exit 1
fi

for old in vol-old-1 vol-old-2; do
  if docker volume inspect "$old" >/dev/null 2>&1; then
    echo "FAIL: Unused volume '$old' still exists."
    exit 1
  fi
done

echo "PASS: Unused volumes removed while active volume preserved."
exit 0

