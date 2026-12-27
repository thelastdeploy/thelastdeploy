#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-advertise-address"

student_exec --step-name "Initialize Swarm with advertise-addr 127.0.0.1 and record addresses" \
  --cmd 'docker swarm init --advertise-addr 127.0.0.1 && N_ADDR=$(docker info --format "{{.Swarm.NodeAddr}}") && M_ADDR=$(docker node inspect self --format "{{.ManagerStatus.Addr}}") && printf "NODE_ADDR=%s\nMANAGER_ADDR=%s\n" "$N_ADDR" "$M_ADDR" > "$HOME/sw-labs/adv-addr/addr.txt" && cat "$HOME/sw-labs/adv-addr/addr.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "MANAGER_ADDR=127.0.0.1:2377"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm advertise address configured."

