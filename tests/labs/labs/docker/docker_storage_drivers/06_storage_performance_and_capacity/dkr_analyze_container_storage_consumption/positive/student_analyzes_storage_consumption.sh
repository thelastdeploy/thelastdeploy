#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-analyze-container-storage-consumption"

student_exec --step-name "Capture docker system df and container writable size" \
  --cmd 'docker system df > "$HOME/sd-labs/capacity/system-df.txt" && docker ps -s --filter "name=^sd-cap-ctr$" --format "{{.Size}}" > "$HOME/sd-labs/capacity/container-size.txt" && cat "$HOME/sd-labs/capacity/system-df.txt" && cat "$HOME/sd-labs/capacity/container-size.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "Images"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container storage consumption analyzed."

