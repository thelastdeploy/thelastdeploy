#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-host-and-container-namespaces"

student_exec --step-name "Compare host PID 1 and container PID namespaces" \
  --cmd 'CPID=$(docker inspect --format "{{.State.Pid}}" nc-cmp-ctr) && printf "host_pid_ns=%s\nctr_pid_ns=%s\n" "$(readlink /proc/1/ns/pid)" "$(readlink "/proc/$CPID/ns/pid")" > "$HOME/nc-labs/ns-cmp/compare.txt" && cat "$HOME/nc-labs/ns-cmp/compare.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "host_pid_ns="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host and container PID namespaces compared."

