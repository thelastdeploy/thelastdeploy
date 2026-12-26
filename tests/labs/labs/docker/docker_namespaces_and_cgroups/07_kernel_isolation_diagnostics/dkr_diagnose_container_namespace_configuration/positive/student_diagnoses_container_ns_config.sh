#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-diagnose-container-namespace-configuration"

student_exec --step-name "Inspect container namespace isolation vs host PID 1" \
  --cmd 'PID=$(docker inspect -f "{{.State.Pid}}" nc-diag-ns-target)
NET_MODE=$(docker inspect -f "{{.HostConfig.NetworkMode}}" nc-diag-ns-target)
NET_ISO="yes"; [ "$(readlink "/proc/$PID/ns/net")" = "$(readlink /proc/1/ns/net)" ] && NET_ISO="no"
PID_ISO="yes"; [ "$(readlink "/proc/$PID/ns/pid")" = "$(readlink /proc/1/ns/pid)" ] && PID_ISO="no"
cat << EOF > "$HOME/nc-labs/diag-ns/report.txt"
HOST_PID=$PID
NETWORK_MODE=$NET_MODE
NET_ISOLATED=$NET_ISO
PID_ISOLATED=$PID_ISO
EOF
cat "$HOME/nc-labs/diag-ns/report.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "NET_ISOLATED=no"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Namespace configuration diagnosed accurately."

