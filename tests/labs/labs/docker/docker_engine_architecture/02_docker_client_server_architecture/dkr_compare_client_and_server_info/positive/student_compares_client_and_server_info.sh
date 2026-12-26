#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Client and Server Info
# Module: docker-engine-architecture
# Section: 02-docker-client-server-architecture
# Lab ID: dkr-compare-client-and-server-info
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-client-and-server-info"

# Step 1: Explore docker info output
student_exec \
  --step-name "Inspect docker info output" \
  --cmd "docker info" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Storage Driver:"

# Step 2: Extract Storage Driver, Cgroup Driver, and Default Runtime
student_exec \
  --step-name "Write engine_info.txt with formatted docker info" \
  --cmd 'mkdir -p "$HOME/docker-arch" && printf "driver=%s\ncgroup=%s\nruntime=%s\n" "$(docker info --format "{{.Driver}}")" "$(docker info --format "{{.CgroupDriver}}")" "$(docker info --format "{{.DefaultRuntime}}")" > "$HOME/docker-arch/engine_info.txt"' \
  --expect-exit-code 0

# Step 3: Self-verify engine_info.txt
student_exec \
  --step-name "Verify engine_info.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/engine_info.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "driver="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Engine storage driver, cgroup driver, and runtime verified."

