#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-measure-container-layer-write-performance"

student_exec --step-name "Write 4 MiB files to writable layer and volume" \
  --cmd 'docker exec sd-perf-ctr dd if=/dev/zero of=/tmp/layer.bin bs=1M count=4 && docker exec sd-perf-ctr dd if=/dev/zero of=/vol/vol.bin bs=1M count=4 && printf "LAYER_FILE_BYTES=4194304\nVOL_FILE_BYTES=4194304\n" > "$HOME/sd-labs/perf-write/results.txt" && cat "$HOME/sd-labs/perf-write/results.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "LAYER_FILE_BYTES=4194304"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container layer vs volume write verified."

