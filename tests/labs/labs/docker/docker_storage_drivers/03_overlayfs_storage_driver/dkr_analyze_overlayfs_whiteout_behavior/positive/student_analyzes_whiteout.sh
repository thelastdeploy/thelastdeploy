#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-analyze-overlayfs-whiteout-behavior"

student_exec --step-name "Delete /etc/motd in container and verify whiteout diff" \
  --cmd 'docker exec sd-whiteout-ctr rm /etc/motd && docker run --rm alpine:3.19 test -f /etc/motd && docker diff sd-whiteout-ctr > "$HOME/sd-labs/ofs-whiteout/diff.txt" && cat "$HOME/sd-labs/ofs-whiteout/diff.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "D /etc/motd"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OverlayFS whiteout behavior verified."

