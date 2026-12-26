#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-container-runtime-errors"

student_exec --step-name "Inspect failing containers" \
  --cmd 'docker inspect -f "{{.Name}} exit={{.State.ExitCode}} oom={{.State.OOMKilled}}" rti-err-127 rti-err-oom' \
  --expect-exit-code 0

student_exec --step-name "Record error classification" \
  --cmd 'mkdir -p "$HOME/rti-labs/rt-errors" && printf "rti-err-127=exit:%s\nrti-err-oom=oom:%s\n" "$(docker inspect -f "{{.State.ExitCode}}" rti-err-127)" "$(docker inspect -f "{{.State.OOMKilled}}" rti-err-oom)" > "$HOME/rti-labs/rt-errors/classification.txt" && cat "$HOME/rti-labs/rt-errors/classification.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "rti-err-127=exit:"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime errors classified."
