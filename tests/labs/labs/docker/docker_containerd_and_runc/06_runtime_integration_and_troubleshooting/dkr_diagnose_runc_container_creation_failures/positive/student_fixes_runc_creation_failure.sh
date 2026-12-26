#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-runc-container-creation-failures"

student_exec --step-name "Fix root.path in config.json and run bundle with runc" \
  --cmd 'cd "$HOME/cr-labs/runc-fail" && jq ".root.path=\"rootfs\"" config.json > config.tmp && mv config.tmp config.json && runc run cr-runc-fixed > "$HOME/cr-labs/runc-fail/fixed.txt" && cat "$HOME/cr-labs/runc-fail/fixed.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "runc-fixed-ok"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: runc bundle root.path failure diagnosed and fixed."
