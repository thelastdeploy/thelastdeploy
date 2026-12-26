#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-copy-on-write-behavior"

student_exec --step-name "Trigger copy-on-write in sd-cow-a and verify isolation in sd-cow-b" \
  --cmd 'docker exec sd-cow-a sh -c "echo \"# cow-modified\" >> /etc/profile" && ! docker exec sd-cow-b grep -q "# cow-modified" /etc/profile && docker diff sd-cow-a > "$HOME/sd-labs/cow/diff.txt" && echo "ISOLATED=true" > "$HOME/sd-labs/cow/status.txt" && cat "$HOME/sd-labs/cow/diff.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "/etc/profile"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Copy-on-write isolation verified."

