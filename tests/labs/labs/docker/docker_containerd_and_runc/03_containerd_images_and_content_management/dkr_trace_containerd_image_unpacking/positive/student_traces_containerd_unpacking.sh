#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-trace-containerd-image-unpacking"

student_exec --step-name "Unpack containerd image and record snapshots" \
  --cmd 'IMG=$(ctr -n tld-lab images ls -q | head -n1) && ctr -n tld-lab images mount "$IMG" /mnt >/dev/null && ctr -n tld-lab images unmount /mnt >/dev/null && ctr -n tld-lab snapshots ls > "$HOME/cr-labs/unpack/snapshots.txt" && cat "$HOME/cr-labs/unpack/snapshots.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "Committed"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd image unpacking into snapshots traced."

