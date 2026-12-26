#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-oci-runtime-compatibility"

student_exec --step-name "Record runc spec version and Docker default runtime" \
  --cmd 'runc --version | grep "^spec:" > "$HOME/oci-labs/rt-compat/compat.txt" && echo "default_runtime=$(docker info --format "{{.DefaultRuntime}}")" >> "$HOME/oci-labs/rt-compat/compat.txt" && cat "$HOME/oci-labs/rt-compat/compat.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "default_runtime="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI runtime spec compatibility inspected and recorded."

