#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Daemon Process
# Module: docker-engine-architecture
# Section: 03-docker-daemon-and-engine
# Lab ID: dkr-inspect-docker-daemon-process
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-daemon-process"

# Step 1: Explore running dockerd and containerd processes
student_exec \
  --step-name "List dockerd and containerd processes" \
  --cmd "pgrep -a dockerd && pgrep -a containerd" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dockerd"

# Step 2: Save dockerd and containerd PIDs
student_exec \
  --step-name "Record dockerd PID to dockerd.pid" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && pgrep -xo dockerd > \"\$HOME/docker-arch/dockerd.pid\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Record containerd PID to containerd.pid" \
  --cmd "pgrep -xo containerd > \"\$HOME/docker-arch/containerd.pid\"" \
  --expect-exit-code 0

# Step 3: Self-verify recorded PIDs
student_exec \
  --step-name "Verify recorded PID files" \
  --cmd "head -n 1 \"\$HOME/docker-arch/dockerd.pid\" \"\$HOME/docker-arch/containerd.pid\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "dockerd.pid"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: dockerd and containerd PIDs verified."
