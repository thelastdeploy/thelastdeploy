#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-build-docker-storage-diagnostic-report"

student_exec --step-name "Collect storage driver and filesystem diagnostic report" \
  --cmd 'D_DRV=$(docker info --format "{{.Driver}}")
ROOT_DIR=$(docker info --format "{{.DockerRootDir}}")
C_DRV=$(docker inspect -f "{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}" sd-diag-ctr)
[ -n "$C_DRV" ] || C_DRV="$D_DRV"
C_FS=$(docker exec sd-diag-ctr stat -fc %T /)
LAYERS=$(docker image inspect -f "{{len .RootFS.Layers}}" alpine:3.19)
cat << EOF > "$HOME/sd-labs/diag-report/storage-report.txt"
DAEMON_DRIVER=$D_DRV
DOCKER_ROOT_DIR=$ROOT_DIR
CONTAINER_DRIVER=$C_DRV
CONTAINER_ROOT_FSTYPE=$C_FS
IMAGE_LAYER_COUNT=$LAYERS
EOF
cat "$HOME/sd-labs/diag-report/storage-report.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DAEMON_DRIVER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker storage diagnostic report verified."

