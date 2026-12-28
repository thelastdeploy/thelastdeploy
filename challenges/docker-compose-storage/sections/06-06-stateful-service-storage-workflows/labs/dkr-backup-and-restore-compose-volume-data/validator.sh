#!/bin/bash
# validator.sh — docker-compose-storage / 06-stateful-service-storage-workflows / dkr-backup-and-restore-compose-volume-data
set -euo pipefail

ARCHIVE="$HOME/cs-labs/compose_backup.tar.gz"
if [ ! -f "$ARCHIVE" ] || ! tar -tzf "$ARCHIVE" 2>/dev/null | grep -q 'records.csv'; then
  echo "FAIL: $ARCHIVE missing or does not contain records.csv."
  exit 1
fi

if ! docker volume inspect cs-restored-vol >/dev/null 2>&1; then
  echo "FAIL: Volume 'cs-restored-vol' does not exist."
  exit 1
fi

REC=$(docker run --rm -v cs-restored-vol:/data alpine:3.18.5 cat /data/records.csv 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$REC" != "id,name" ]; then
  echo "FAIL: Expected /data/records.csv in 'cs-restored-vol' to contain 'id,name', got '${REC:-<missing>}'."
  exit 1
fi

echo "PASS: Compose volume backed up and restored."
exit 0

