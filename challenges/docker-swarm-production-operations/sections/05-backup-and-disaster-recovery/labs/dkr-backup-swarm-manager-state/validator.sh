#!/bin/bash
set -euo pipefail

DIR="$HOME/swops-labs/backup"
ARC="$DIR/swarm-backup.tar.gz"
SHA="$DIR/swarm-backup.tar.gz.sha256"

if [[ ! -f "$ARC" || ! -f "$SHA" ]]; then
  echo "FAIL: Missing $ARC or $SHA."
  exit 1
fi

tar -tzf "$ARC" | grep -q "wal-001.snap" || { echo "FAIL: Archive missing wal-001.snap."; exit 1; }
(cd "$DIR" && sha256sum -c swarm-backup.tar.gz.sha256 >/dev/null 2>&1) || { echo "FAIL: Checksum verification failed."; exit 1; }

echo "PASS: Swarm manager state backup and checksum verified."

