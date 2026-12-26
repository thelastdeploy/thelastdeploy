#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-overlayfs-copy-up-operation"

student_exec --step-name "Trigger copy-up on /etc/services and record before/after inodes" \
  --cmd 'BEFORE=$(docker exec sd-copyup-ctr stat -c %i /etc/services) && docker exec sd-copyup-ctr sh -c "echo \"# copyup-test\" >> /etc/services" && AFTER=$(docker exec sd-copyup-ctr stat -c %i /etc/services) && docker diff sd-copyup-ctr | grep -q "/etc/services" && printf "BEFORE_INODE=%s\nAFTER_INODE=%s\nDIFF_LOGGED=true\n" "$BEFORE" "$AFTER" > "$HOME/sd-labs/ofs-copyup/copyup.txt" && cat "$HOME/sd-labs/ofs-copyup/copyup.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DIFF_LOGGED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OverlayFS copy-up operation investigated."

