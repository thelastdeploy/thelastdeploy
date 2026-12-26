#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Docker Engine Version
# Module: docker-engine-architecture
# Section: 02-docker-client-server-architecture
# Lab ID: dkr-inspect-docker-engine-version
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-docker-engine-version"

# Step 1: Explore full docker version output
student_exec \
  --step-name "Inspect docker version output" \
  --cmd "docker version" \
  --expect-exit-code 0 \
  --expect-stdout-contains "Server:"

# Step 2: Extract Server Engine version and Server API version
student_exec \
  --step-name "Save Server Engine version to server_version.txt" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && docker version --format '{{.Server.Version}}' > \"\$HOME/docker-arch/server_version.txt\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Save Server API version to api_version.txt" \
  --cmd "docker version --format '{{.Server.APIVersion}}' > \"\$HOME/docker-arch/api_version.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify saved files
student_exec \
  --step-name "Verify saved version files are non-empty" \
  --cmd "head -n 1 \"\$HOME/docker-arch/server_version.txt\" \"\$HOME/docker-arch/api_version.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "server_version.txt"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker Engine server and API versions verified."

