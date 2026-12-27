#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-identify-active-docker-storage-driver"

student_exec --step-name "Record active Docker storage driver and kernel release" \
  --cmd 'DRV=$(docker info --format "{{.Driver}}") && KERN=$(uname -r) && printf "DRIVER=%s\nKERNEL=%s\n" "$DRV" "$KERN" > "$HOME/sd-labs/active-driver/info.txt" && cat "$HOME/sd-labs/active-driver/info.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DRIVER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Active storage driver identified."

