#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-explore-containerd-snapshotter-concepts"

student_exec --step-name "Inspect snapshotter mode and daemon.json presence" \
  --cmd 'DRV=$(docker info --format "{{.Driver}}")
CIS="false"; docker info 2>/dev/null | grep -qi "io.containerd.snapshotter" && CIS="true"
DJSON="false"; [ -f /etc/docker/daemon.json ] && DJSON="true"
cat << EOF > "$HOME/sd-labs/snap-concepts/concepts.txt"
DOCKER_DRIVER=$DRV
CONTAINERD_IMAGE_STORE=$CIS
DAEMON_JSON_EXISTS=$DJSON
EOF
cat "$HOME/sd-labs/snap-concepts/concepts.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DOCKER_DRIVER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Containerd snapshotter concepts explored."

