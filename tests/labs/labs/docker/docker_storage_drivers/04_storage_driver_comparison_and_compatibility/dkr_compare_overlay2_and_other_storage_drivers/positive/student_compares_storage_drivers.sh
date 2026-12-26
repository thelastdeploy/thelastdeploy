#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-overlay2-and-other-storage-drivers"

student_exec --step-name "Compare overlay and vfs driver characteristics" \
  --cmd 'DRV=$(docker info --format "{{.Driver}}")
HAS_OFS="no"; grep -q overlay /proc/filesystems && HAS_OFS="yes"
cat << EOF > "$HOME/sd-labs/driver-compare/comparison.txt"
ACTIVE_DRIVER=$DRV
OVERLAY_IN_PROC_FILESYSTEMS=$HAS_OFS
VFS_USES_COW=no
OVERLAY_USES_COW=yes
EOF
cat "$HOME/sd-labs/driver-compare/comparison.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "OVERLAY_USES_COW=yes"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Storage driver comparison verified."

