#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Identifies Build Cache Invalidation
# Module: docker-build-contexts-and-cache
# Section: 04-build-cache-fundamentals
# Lab ID: dkr-identify-build-cache-invalidation
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-identify-build-cache-invalidation"

# Step 1: Inspect initial app.txt and Dockerfile
student_exec \
  --step-name "Inspect $HOME/bc-labs/invalidate/app.txt and Dockerfile" \
  --cmd "cat \"\$HOME/bc-labs/invalidate/app.txt\" && cat \"\$HOME/bc-labs/invalidate/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v1"

# Step 2: Update app.txt to v2, rebuild with --progress=plain, and record invalidation
student_exec \
  --step-name "Update app.txt to v2 and rebuild bc-inv:1.0" \
  --cmd "echo 'v2' > \"\$HOME/bc-labs/invalidate/app.txt\" && docker build -t bc-inv:1.0 \"\$HOME/bc-labs/invalidate\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Record invalidation trigger in invalidation.txt" \
  --cmd "printf 'trigger=COPY\ndownstream_rebuilt=yes\n' > \"\$HOME/bc-labs/invalidation.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify updated image and invalidation.txt
student_exec \
  --step-name "Verify /app.txt in bc-inv:1.0 is v2" \
  --cmd "docker run --rm bc-inv:1.0 cat /app.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "v2"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Build cache invalidation identified and rebuilt."

