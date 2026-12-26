#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-container-layer-mount-failures"

student_exec --step-name "Inspect mount error log and live daemon driver" \
  --cmd 'grep -q "ENOENT" "$HOME/sd-labs/diag-mount/mount-error.log" && LIVE_DRV=$(docker info --format "{{.Driver}}") && cat << EOF > "$HOME/sd-labs/diag-mount/investigation.txt"
FAILED_DRIVER=overlay2
ERROR_CODE=ENOENT
LIVE_DAEMON_DRIVER=$LIVE_DRV
MANUAL_STORAGE_EDIT_SAFE=no
EOF
cat "$HOME/sd-labs/diag-mount/investigation.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ERROR_CODE=ENOENT"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container layer mount failure investigated."

