#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-review-containerd-runtime-plugin-status"

student_exec --step-name "List loaded containerd plugins" \
  --cmd 'ctr plugins ls > "$HOME/cr-labs/plugins/plugins.txt" && grep overlayfs "$HOME/cr-labs/plugins/plugins.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "overlayfs"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd plugin status reviewed."

