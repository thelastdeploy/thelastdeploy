#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-storage-driver-filesystem-support"

student_exec --step-name "Record DockerRootDir, host root fstype, and DriverStatus JSON" \
  --cmd 'ROOT_DIR=$(docker info --format "{{.DockerRootDir}}")
HOST_FS=$(stat -fc %T /)
DRV_STATUS=$(docker info --format "{{json .DriverStatus}}")
printf "DOCKER_ROOT_DIR=%s\nHOST_ROOT_FSTYPE=%s\nDRIVER_STATUS_JSON=%s\n" "$ROOT_DIR" "$HOST_FS" "$DRV_STATUS" > "$HOME/sd-labs/fs-support/support.txt"
cat "$HOME/sd-labs/fs-support/support.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DRIVER_STATUS_JSON="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Storage driver filesystem support inspected."

