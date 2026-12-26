#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Unexpected Build Context Files
# Module: docker-build-contexts-and-cache
# Section: 03-dockerignore-and-context-exclusion
# Lab ID: dkr-debug-unexpected-build-context-files
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-unexpected-build-context-files"

# Step 1: Inspect broken .dockerignore
student_exec \
  --step-name "Inspect broken .dockerignore in $HOME/bc-labs/debug" \
  --cmd "cat \"\$HOME/bc-labs/debug/.dockerignore\" && ls -la \"\$HOME/bc-labs/debug\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "notes.md"

# Step 2: Fix .dockerignore typos and build bc-debug:1.0
student_exec \
  --step-name "Fix .dockerignore patterns for build-artifacts/ and notes.md" \
  --cmd "printf 'build-artifacts/\nnotes.md\n' > \"\$HOME/bc-labs/debug/.dockerignore\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build bc-debug:1.0" \
  --cmd "docker build -t bc-debug:1.0 \"\$HOME/bc-labs/debug\"" \
  --expect-exit-code 0

# Step 3: Self-verify /app contents in bc-debug:1.0
student_exec \
  --step-name "Verify app.conf is kept and excluded files are absent" \
  --cmd "docker run --rm bc-debug:1.0 ls -la /app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app.conf"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Fixed .dockerignore rules and excluded unexpected files."

