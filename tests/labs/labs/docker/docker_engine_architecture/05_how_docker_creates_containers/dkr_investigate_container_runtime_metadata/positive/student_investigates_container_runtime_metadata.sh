#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Runtime Metadata
# Module: docker-engine-architecture
# Section: 05-how-docker-creates-containers
# Lab ID: dkr-investigate-container-runtime-metadata
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-runtime-metadata"

# Step 1: Inspect arch-meta-target container
student_exec \
  --step-name "Inspect arch-meta-target runtime metadata" \
  --cmd "docker inspect arch-meta-target --format 'runtime={{.HostConfig.Runtime}} network_mode={{.HostConfig.NetworkMode}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "runtime="

# Step 2: Save metadata to runtime_meta.txt
student_exec \
  --step-name "Write runtime_meta.txt" \
  --cmd 'mkdir -p "$HOME/docker-arch" && GD=$(docker inspect arch-meta-target --format "{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}") && [ -n "$GD" ] || GD=$(docker info --format "{{.Driver}}") && printf "runtime=%s\nnetwork_mode=%s\ngraph_driver=%s\n" "$(docker inspect arch-meta-target --format "{{.HostConfig.Runtime}}")" "$(docker inspect arch-meta-target --format "{{.HostConfig.NetworkMode}}")" "$GD" > "$HOME/docker-arch/runtime_meta.txt"' \
  --expect-exit-code 0

# Step 3: Self-verify runtime_meta.txt
student_exec \
  --step-name "Verify runtime_meta.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/runtime_meta.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "graph_driver="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime metadata verified."
