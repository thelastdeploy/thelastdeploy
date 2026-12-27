#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-map-container-to-kernel-isolation-boundaries"

student_exec --step-name "Map container PID namespace, net namespace, and cgroup" \
  --cmd 'PID=$(docker inspect --format "{{.State.Pid}}" nc-map-ctr) && printf "pid_ns=%s\nnet_ns=%s\ncgroup=%s\n" "$(readlink "/proc/$PID/ns/pid")" "$(readlink "/proc/$PID/ns/net")" "$(head -n1 "/proc/$PID/cgroup")" > "$HOME/nc-labs/map-bnd/boundaries.txt" && cat "$HOME/nc-labs/map-bnd/boundaries.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "pid_ns=pid:["

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container mapped to kernel namespace and cgroup boundaries."

