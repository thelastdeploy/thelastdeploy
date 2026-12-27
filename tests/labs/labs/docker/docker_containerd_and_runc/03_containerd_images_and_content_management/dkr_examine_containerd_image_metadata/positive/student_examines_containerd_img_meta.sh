#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-containerd-image-metadata"

student_exec --step-name "Inspect containerd image metadata JSON" \
  --cmd 'IMG=$(ctr -n tld-lab images ls -q | head -n1) && ctr -n tld-lab images inspect --content "$IMG" > "$HOME/cr-labs/ctrd-img-meta/info.json" && cat "$HOME/cr-labs/ctrd-img-meta/info.json"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "digest"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd image metadata inspected."

