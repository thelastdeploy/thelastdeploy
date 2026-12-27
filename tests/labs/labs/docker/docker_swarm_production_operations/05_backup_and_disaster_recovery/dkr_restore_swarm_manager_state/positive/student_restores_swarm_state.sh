#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-restore-swarm-manager-state"

student_exec --step-name "Extract Swarm backup into isolated target directory" \
  --cmd 'tar -xzf "$HOME/swops-labs/restore/swarm-backup.tar.gz" -C "$HOME/swops-labs/restore/target" && test -f "$HOME/swops-labs/restore/target/swarm/raft/state.snap" && test -f "$HOME/swops-labs/restore/target/swarm/certificates/swarm-root-ca.crt" && echo "RESTORED=true" > "$HOME/swops-labs/restore/status.txt" && cat "$HOME/swops-labs/restore/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "RESTORED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm manager state restored into isolated target."

