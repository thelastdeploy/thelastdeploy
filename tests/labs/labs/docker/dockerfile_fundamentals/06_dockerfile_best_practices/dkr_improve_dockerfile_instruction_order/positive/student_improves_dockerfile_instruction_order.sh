#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Improves Dockerfile Instruction Order
# Module: dockerfile-fundamentals
# Section: 06-dockerfile-best-practices
# Lab ID: dkr-improve-dockerfile-instruction-order
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-improve-dockerfile-instruction-order"

# Step 1: Inspect initial Dockerfile order
student_exec \
  --step-name "Inspect initial Dockerfile in $HOME/df-labs/order" \
  --cmd "cat \"\$HOME/df-labs/order/Dockerfile\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "COPY app.txt"

# Step 2: Reorder RUN before COPY and build df-ordered:1.0
student_exec \
  --step-name "Reorder RUN before COPY and build df-ordered:1.0" \
  --cmd "printf 'FROM alpine:3.18.5\nRUN echo deps-installed > /deps.txt\nCOPY app.txt /app/app.txt\n' > \"\$HOME/df-labs/order/Dockerfile\" && docker build -t df-ordered:1.0 \"\$HOME/df-labs/order\"" \
  --expect-exit-code 0

# Step 3: Self-verify built image files
student_exec \
  --step-name "Verify /deps.txt and /app/app.txt in df-ordered:1.0" \
  --cmd "docker run --rm df-ordered:1.0 sh -c 'cat /deps.txt && cat /app/app.txt'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "deps-installed"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Dockerfile instruction order improved for caching."

