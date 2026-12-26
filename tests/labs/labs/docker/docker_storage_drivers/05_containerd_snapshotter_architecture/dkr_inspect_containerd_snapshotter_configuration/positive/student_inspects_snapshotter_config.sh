#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-snapshotter-configuration"

student_exec --step-name "Inspect containerd socket, ctr binary, and Docker driver" \
  --cmd 'SOCK="no"; [ -S /run/containerd/containerd.sock ] && SOCK="yes"
CTR="no"; command -v ctr >/dev/null 2>&1 && CTR="yes"
DRV=$(docker info --format "{{.Driver}}")
cat << EOF > "$HOME/sd-labs/snap-config/config.txt"
CONTAINERD_SOCK_EXISTS=$SOCK
CTR_INSTALLED=$CTR
DOCKER_DRIVER=$DRV
EOF
cat "$HOME/sd-labs/snap-config/config.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CONTAINERD_SOCK_EXISTS="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Containerd snapshotter configuration inspected."

