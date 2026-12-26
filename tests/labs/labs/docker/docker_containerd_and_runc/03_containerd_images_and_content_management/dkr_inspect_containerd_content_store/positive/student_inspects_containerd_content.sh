#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-content-store"

student_exec --step-name "List blobs in containerd content store" \
  --cmd 'ctr -n tld-lab content ls > "$HOME/cr-labs/ctrd-content/blobs.txt" && cat "$HOME/cr-labs/ctrd-content/blobs.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd content store inspected."

