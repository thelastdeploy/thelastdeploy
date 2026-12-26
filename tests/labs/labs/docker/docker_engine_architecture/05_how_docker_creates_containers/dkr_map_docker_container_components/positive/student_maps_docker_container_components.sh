#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Maps Docker Container Components
# Module: docker-engine-architecture
# Section: 05-how-docker-creates-containers
# Lab ID: dkr-map-docker-container-components
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-map-docker-container-components"

# Step 1: Explore daemon and container process chain
student_exec \
  --step-name "Check dockerd, containerd, and arch-map-target processes" \
  --cmd "pgrep -xo dockerd && pgrep -xo containerd && docker inspect arch-map-target --format '{{.State.Pid}}'" \
  --expect-exit-code 0

# Step 2: Map all four PIDs to component_map.txt
student_exec \
  --step-name "Write component_map.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && DPID=\$(pgrep -xo dockerd) && CDPID=\$(pgrep -xo containerd) && CPID=\$(docker inspect arch-map-target --format '{{.State.Pid}}') && SPID=\$(ps -o ppid= -p \"\$CPID\" | xargs) && printf 'dockerd_pid=%s\ncontainerd_pid=%s\nshim_pid=%s\ncontainer_pid=%s\n' \"\$DPID\" \"\$CDPID\" \"\$SPID\" \"\$CPID\" > \"\$HOME/docker-arch/component_map.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify component_map.txt
student_exec \
  --step-name "Verify component_map.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/component_map.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dockerd_pid="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Full Docker component process chain mapped accurately."
