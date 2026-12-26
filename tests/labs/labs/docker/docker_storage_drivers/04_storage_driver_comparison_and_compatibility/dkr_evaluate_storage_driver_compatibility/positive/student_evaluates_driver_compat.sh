#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-evaluate-storage-driver-compatibility"

student_exec --step-name "Evaluate snapshotter and rootless compatibility" \
  --cmd 'DRV=$(docker info --format "{{.Driver}}")
SNAP="no"; docker info 2>/dev/null | grep -qi "io.containerd.snapshotter" && SNAP="yes"
ROOTLESS="no"; docker info --format "{{.SecurityOptions}}" | grep -qi "rootless" && ROOTLESS="yes"
cat << EOF > "$HOME/sd-labs/compat/eval.txt"
DRIVER=$DRV
SNAPSHOTTER_ENABLED=$SNAP
ROOTLESS=$ROOTLESS
EOF
cat "$HOME/sd-labs/compat/eval.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SNAPSHOTTER_ENABLED="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Storage driver compatibility evaluated."

