#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-storage-driver-initialization-failures"

student_exec --step-name "Inspect daemon.json and startup log and record diagnosis" \
  --cmd 'grep -q "d_type" "$HOME/sd-labs/diag-init/dockerd-startup.log" && cat << "EOF" > "$HOME/sd-labs/diag-init/diagnosis.txt"
CONFIGURED_DRIVER=overlay2
DATA_ROOT=/mnt/xfs-data/docker
ROOT_CAUSE=missing_d_type
REMEDIATION=reformat_xfs_with_ftype_1
EOF
cat "$HOME/sd-labs/diag-init/diagnosis.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ROOT_CAUSE=missing_d_type"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Storage driver initialization failure diagnosed."

