#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-daemon-status"

student_exec --step-name "Verify containerd socket and save ctr version" \
  --cmd 'test -S /run/containerd/containerd.sock && ctr version > "$HOME/cr-labs/ctrd-status/version.txt" && cat "$HOME/cr-labs/ctrd-status/version.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "Server:"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd daemon status and version inspected."

