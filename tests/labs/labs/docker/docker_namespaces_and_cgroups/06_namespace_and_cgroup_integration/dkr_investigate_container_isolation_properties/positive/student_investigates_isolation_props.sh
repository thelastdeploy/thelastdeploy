#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-investigate-container-isolation-properties"

student_exec --step-name "Compare isolated vs --pid=host PID namespaces" \
  --cmd 'HNS=$(readlink /proc/1/ns/pid) && P_DEF=$(docker inspect --format "{{.State.Pid}}" nc-iso-default) && P_HST=$(docker inspect --format "{{.State.Pid}}" nc-iso-hostpid) && [ "$(readlink "/proc/$P_DEF/ns/pid")" != "$HNS" ] && [ "$(readlink "/proc/$P_HST/ns/pid")" = "$HNS" ] && printf "isolated=nc-iso-default\nshared_pid=nc-iso-hostpid\n" > "$HOME/nc-labs/iso-prop/props.txt" && cat "$HOME/nc-labs/iso-prop/props.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "isolated=nc-iso-default"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container PID namespace isolation properties investigated."

