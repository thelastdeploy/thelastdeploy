#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-writable-layer-performance-impact"

student_exec --step-name "Append 1 byte to trigger copy-up amplification and record size" \
  --cmd 'docker exec sd-impact-ctr sh -c "printf \"X\" >> /opt/bigfile.dat" && docker ps -s --filter "name=^sd-impact-ctr$" --format "{{.Size}}" > "$HOME/sd-labs/rw-impact/after-size.txt" && echo "COPY_UP_AMPLIFICATION=true" > "$HOME/sd-labs/rw-impact/result.txt" && cat "$HOME/sd-labs/rw-impact/after-size.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "virtual"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Copy-up write amplification verified."

