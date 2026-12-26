#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-backup-swarm-manager-state"

student_exec --step-name "Archive Swarm state directory and generate SHA-256 checksum" \
  --cmd 'tar -czf "$HOME/swops-labs/backup/swarm-backup.tar.gz" -C "$HOME/swops-labs/backup" source-swarm && (cd "$HOME/swops-labs/backup" && sha256sum swarm-backup.tar.gz > swarm-backup.tar.gz.sha256 && cat swarm-backup.tar.gz.sha256)' \
  --expect-exit-code 0 \
  --expect-stdout-contains "swarm-backup.tar.gz"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager state backup and checksum verified."

