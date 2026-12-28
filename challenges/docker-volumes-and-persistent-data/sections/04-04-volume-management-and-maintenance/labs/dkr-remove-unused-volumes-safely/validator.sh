#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 04-volume-management-and-maintenance / dkr-remove-unused-volumes-safely
set -euo pipefail

if ! docker volume inspect vol-active-data >/dev/null 2>&1; then
  echo "FAIL: Active volume 'vol-active-data' was removed."
  exit 1
fi

for v in vol-dangling-a vol-dangling-b; do
  if docker volume inspect "$v" >/dev/null 2>&1; then
    echo "FAIL: Dangling volume '$v' still exists."
    exit 1
  fi
done

echo "PASS: Unused dangling volumes safely removed."
exit 0

