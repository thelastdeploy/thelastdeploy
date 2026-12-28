#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 04-volume-management-and-maintenance / dkr-restore-volume-data
set -euo pipefail

if ! docker volume inspect vol-restore-dst >/dev/null 2>&1; then
  echo "FAIL: Volume 'vol-restore-dst' does not exist."
  exit 1
fi

OUT=$(docker run --rm -v vol-restore-dst:/data alpine:3.18.5 cat /data/app.dat 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$OUT" != "restored-data" ]; then
  echo "FAIL: Expected /data/app.dat in vol-restore-dst to contain 'restored-data', got '${OUT:-<missing>}'."
  exit 1
fi

echo "PASS: Archive restored into vol-restore-dst."
exit 0

