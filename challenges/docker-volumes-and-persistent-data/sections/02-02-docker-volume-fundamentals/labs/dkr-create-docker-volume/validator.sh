#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 02-docker-volume-fundamentals / dkr-create-docker-volume
set -euo pipefail

if ! docker volume inspect vol-app-data >/dev/null 2>&1; then
  echo "FAIL: Volume 'vol-app-data' does not exist."
  exit 1
fi

LBL=$(docker volume inspect vol-app-data --format '{{index .Labels "env"}}')
if [ "$LBL" != "staging" ]; then
  echo "FAIL: Expected label env='staging' on vol-app-data, got '$LBL'."
  exit 1
fi

echo "PASS: Volume 'vol-app-data' created with label env=staging."
exit 0

