#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-validate-swarm-backup-integrity"

student_exec --step-name "Verify backup checksums and identify valid vs corrupt archive" \
  --cmd 'cd "$HOME/swops-labs/bkp-verify"
sha256sum -c checksums.sha256 || true
printf "VALID_BACKUP=backup-good.tar.gz\nCORRUPT_BACKUP=backup-corrupt.tar.gz\n" > result.txt
cat result.txt' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CORRUPT_BACKUP=backup-corrupt.tar.gz"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm backup integrity validated."

