#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-container-namespace-identifiers"

student_exec --step-name "Compare shared network namespace inode IDs" \
  --cmd 'P1=$(docker inspect --format "{{.State.Pid}}" nc-base-net) && P2=$(docker inspect --format "{{.State.Pid}}" nc-share-net) && printf "base_net=%s\nshared_net=%s\n" "$(readlink "/proc/$P1/ns/net")" "$(readlink "/proc/$P2/ns/net")" > "$HOME/nc-labs/ns-ids/shared-net.txt" && cat "$HOME/nc-labs/ns-ids/shared-net.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "shared_net=net:["

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Shared container network namespace inode verified"

