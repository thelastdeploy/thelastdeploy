#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reduces Unnecessary Image Content
# Module: dockerfile-fundamentals
# Section: 06-dockerfile-best-practices
# Lab ID: dkr-reduce-unnecessary-image-content
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-reduce-unnecessary-image-content"

# Step 1: Inspect build context files
student_exec \
  --step-name "Inspect $HOME/df-labs/ignore build context" \
  --cmd "ls -la \"\$HOME/df-labs/ignore\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "secret.key"

# Step 2: Create .dockerignore and Dockerfile, then build df-clean:1.0
student_exec \
  --step-name "Create .dockerignore excluding *.key and .git" \
  --cmd "printf '*.key\n.git\n' > \"\$HOME/df-labs/ignore/.dockerignore\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Write Dockerfile and build df-clean:1.0" \
  --cmd "printf 'FROM alpine:3.18.5\nWORKDIR /app\nCOPY . .\n' > \"\$HOME/df-labs/ignore/Dockerfile\" && docker build -t df-clean:1.0 \"\$HOME/df-labs/ignore\"" \
  --expect-exit-code 0

# Step 3: Self-verify /app contents inside df-clean:1.0
student_exec \
  --step-name "Verify only app.txt is present in /app" \
  --cmd "docker run --rm df-clean:1.0 ls -la /app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app.txt"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: .dockerignore excluded sensitive and unused files."

