#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-evaluate-swarm-cluster-capacity"

student_exec --step-name "Inspect Swarm node NanoCPUs and MemoryBytes capacity" \
  --cmd 'CPUS=$(docker node inspect self -f "{{.Description.Resources.NanoCPUs}}") && MEM=$(docker node inspect self -f "{{.Description.Resources.MemoryBytes}}") && printf "NANO_CPUS=%s\nMEMORY_BYTES=%s\n" "$CPUS" "$MEM" > "$HOME/swops-labs/capacity/node-capacity.txt" && cat "$HOME/swops-labs/capacity/node-capacity.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "MEMORY_BYTES="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm cluster capacity evaluated."

