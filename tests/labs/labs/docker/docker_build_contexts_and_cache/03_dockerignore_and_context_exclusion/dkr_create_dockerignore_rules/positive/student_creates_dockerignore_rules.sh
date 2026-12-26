#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates .dockerignore Rules
# Module: docker-build-contexts-and-cache
# Section: 03-dockerignore-and-context-exclusion
# Lab ID: dkr-create-dockerignore-rules
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-dockerignore-rules"

# Step 1: Inspect build context files
student_exec \
  --step-name "Inspect $HOME/bc-labs/rules directory" \
  --cmd "ls -la \"\$HOME/bc-labs/rules\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "debug.log"

# Step 2: Create .dockerignore and build bc-rules:1.0
student_exec \
  --step-name "Create .dockerignore excluding *.log and tmp/" \
  --cmd "printf '*.log\ntmp/\n' > \"\$HOME/bc-labs/rules/.dockerignore\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build bc-rules:1.0" \
  --cmd "docker build -t bc-rules:1.0 \"\$HOME/bc-labs/rules\"" \
  --expect-exit-code 0

# Step 3: Self-verify /app contents in bc-rules:1.0
student_exec \
  --step-name "Verify only app.py and Dockerfile are in /app" \
  --cmd "docker run --rm bc-rules:1.0 ls -la /app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app.py"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: .dockerignore rules excluded logs and tmp directory."

