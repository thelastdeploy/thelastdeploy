#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 04-volume-management-and-maintenance / dkr-backup-volume-data
set -euo pipefail

ARCHIVE="$HOME/vol-labs/backup.tar.gz"

if [ ! -f "$ARCHIVE" ] || [ ! -s "$ARCHIVE" ]; then
  echo "FAIL: $ARCHIVE not found or is empty."
  exit 1
fi

LIST=$(tar -tzf "$ARCHIVE" 2>/dev/null || true)
if ! echo "$LIST" | grep -q 'config.yaml'; then
  echo "FAIL: 'config.yaml' not found in $ARCHIVE."
  exit 1
fi

if ! echo "$LIST" | grep -q 'state.db'; then
  echo "FAIL: 'state.db' not found in $ARCHIVE."
  exit 1
fi

echo "PASS: Volume data archived into backup.tar.gz."
exit 0

