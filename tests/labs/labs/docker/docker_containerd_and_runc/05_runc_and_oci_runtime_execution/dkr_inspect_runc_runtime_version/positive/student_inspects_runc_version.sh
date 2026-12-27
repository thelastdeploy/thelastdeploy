#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-runc-runtime-version"

student_exec --step-name "Save runc version output" \
  --cmd 'runc --version > "$HOME/cr-labs/runc-ver/runc-version.txt" && cat "$HOME/cr-labs/runc-ver/runc-version.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "runc version"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: runc runtime version inspected."
