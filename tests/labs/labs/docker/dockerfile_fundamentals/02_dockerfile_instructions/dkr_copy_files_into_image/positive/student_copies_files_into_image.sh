#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Copies Files into Image
# Module: dockerfile-fundamentals
# Section: 02-dockerfile-instructions
# Lab ID: dkr-copy-files-into-image
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-copy-files-into-image"

# Step 1: Inspect seeded app.conf in build context
student_exec \
  --step-name "Inspect seeded app.conf" \
  --cmd "cat \"\$HOME/df-labs/copy/app.conf\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "port=8080"

# Step 2: Write Dockerfile with COPY and build df-copy:1.0
student_exec \
  --step-name "Write Dockerfile with COPY instruction" \
  --cmd "printf 'FROM alpine:3.18.5\nCOPY app.conf /etc/app/app.conf\n' > \"\$HOME/df-labs/copy/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-copy:1.0" \
  --cmd "docker build -t df-copy:1.0 \"\$HOME/df-labs/copy\"" \
  --expect-exit-code 0

# Step 3: Self-verify /etc/app/app.conf inside image
student_exec \
  --step-name "Verify /etc/app/app.conf in df-copy:1.0" \
  --cmd "docker run --rm df-copy:1.0 cat /etc/app/app.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "port=8080"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: File copied into image via COPY."

