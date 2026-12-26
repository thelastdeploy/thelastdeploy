#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Local Build Context
# Module: docker-build-contexts-and-cache
# Section: 02-local-build-contexts-and-file-inclusion
# Lab ID: dkr-inspect-local-build-context
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-local-build-context"

# Step 1: Inspect build context directory
student_exec \
  --step-name "Inspect $HOME/bc-labs/inspect build context" \
  --cmd "ls -la \"\$HOME/bc-labs/inspect\" && cat \"\$HOME/bc-labs/inspect/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "COPY . ."

# Step 2: Build bc-inspect:1.0 and list files in /ctx
student_exec \
  --step-name "Build bc-inspect:1.0" \
  --cmd "docker build -t bc-inspect:1.0 \"\$HOME/bc-labs/inspect\"" \
  --expect-exit-code 0

student_exec \
  --step-name "List files under /ctx and save to context_files.txt" \
  --cmd "docker run --rm bc-inspect:1.0 find /ctx -type f | sort > \"\$HOME/bc-labs/context_files.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify context_files.txt
student_exec \
  --step-name "Verify context_files.txt contents" \
  --cmd "cat \"\$HOME/bc-labs/context_files.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "/ctx/src/app.txt"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build context files inspected and recorded."

