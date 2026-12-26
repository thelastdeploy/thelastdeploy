#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-list-containerd-managed-images"

student_exec --step-name "List containerd images in tld-lab namespace" \
  --cmd 'ctr -n tld-lab images ls > "$HOME/cr-labs/ctrd-imgs/images.txt" && cat "$HOME/cr-labs/ctrd-imgs/images.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "alpine:3.18.5"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd-managed images listed."

