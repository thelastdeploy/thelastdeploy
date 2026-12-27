#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Docker Client and Server
# Module: docker-engine-architecture
# Section: 02-docker-client-server-architecture
# Lab ID: dkr-identify-docker-client-and-server
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-docker-client-and-server"

# Step 1: Explore docker client binary and daemon socket
student_exec \
  --step-name "Locate docker client binary" \
  --cmd "command -v docker" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker"

student_exec \
  --step-name "Inspect Docker daemon Unix socket" \
  --cmd "ls -l /var/run/docker.sock" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker.sock"

# Step 2: Record client binary path and daemon socket
student_exec \
  --step-name "Write client and socket details to client_server.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && printf 'client=%s\nsocket=/var/run/docker.sock\n' \"\$(command -v docker)\" > \"\$HOME/docker-arch/client_server.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify output file
student_exec \
  --step-name "Verify client_server.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/client_server.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "socket=/var/run/docker.sock"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker client binary and daemon socket identified."

