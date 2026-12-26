#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Excludes Sensitive Files from Build Context
# Module: docker-build-contexts-and-cache
# Section: 03-dockerignore-and-context-exclusion
# Lab ID: dkr-exclude-sensitive-files-from-build-context
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-exclude-sensitive-files-from-build-context"

# Step 1: Inspect sensitive files in build context
student_exec \
  --step-name "Inspect $HOME/bc-labs/secrets directory" \
  --cmd "ls -la \"\$HOME/bc-labs/secrets\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "creds.pem"

# Step 2: Create .dockerignore and build bc-safe:1.0
student_exec \
  --step-name "Create .dockerignore excluding .env, *.pem, and .ssh/" \
  --cmd "printf '.env\n*.pem\n.ssh/\n' > \"\$HOME/bc-labs/secrets/.dockerignore\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build bc-safe:1.0" \
  --cmd "docker build -t bc-safe:1.0 \"\$HOME/bc-labs/secrets\"" \
  --expect-exit-code 0

# Step 3: Self-verify /app contents in bc-safe:1.0
student_exec \
  --step-name "Verify server.txt is present in /app" \
  --cmd "docker run --rm bc-safe:1.0 ls -la /app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "server.txt"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Sensitive files excluded from build context."

