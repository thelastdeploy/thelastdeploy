#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-measure-container-writable-layer-growth"

student_exec --step-name "Write 5 MiB payload and record writable layer size" \
  --cmd 'docker exec sd-rw-ctr dd if=/dev/zero of=/tmp/payload.bin bs=1M count=5 && docker ps -s --filter "name=^sd-rw-ctr$" --format "{{.Size}}" > "$HOME/sd-labs/rw-growth/size.txt" && cat "$HOME/sd-labs/rw-growth/size.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "virtual"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container writable layer growth measured."

