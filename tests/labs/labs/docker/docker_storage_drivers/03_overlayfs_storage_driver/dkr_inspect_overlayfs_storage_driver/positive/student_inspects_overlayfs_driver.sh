#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-overlayfs-storage-driver"

student_exec --step-name "Record daemon and container OverlayFS driver names" \
  --cmd 'D_DRV=$(docker info --format "{{.Driver}}") && C_DRV=$(docker inspect -f "{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}" sd-ofs-ctr) && { [ -n "$C_DRV" ] || C_DRV="$D_DRV"; } && printf "DAEMON_DRIVER=%s\nCONTAINER_DRIVER=%s\n" "$D_DRV" "$C_DRV" > "$HOME/sd-labs/ofs-driver/driver.txt" && cat "$HOME/sd-labs/ofs-driver/driver.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DAEMON_DRIVER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OverlayFS storage driver inspected."

