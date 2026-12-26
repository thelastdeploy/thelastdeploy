#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-containerd-runtime-errors"

student_exec --step-name "Inspect failed container error and record diagnosis" \
  --cmd 'docker inspect --format "exit={{.State.ExitCode}} err={{.State.Error}}" cr-ctrd-err > "$HOME/cr-labs/ctrd-err/diagnosis.txt" && cat "$HOME/cr-labs/ctrd-err/diagnosis.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "exit="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd/runc runtime error diagnosed."
