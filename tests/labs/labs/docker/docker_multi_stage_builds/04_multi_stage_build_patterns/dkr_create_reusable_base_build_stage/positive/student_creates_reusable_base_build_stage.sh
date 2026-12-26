#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Reusable Base Build Stage
# Module: docker-multi-stage-builds
# Section: 04-multi-stage-build-patterns
# Lab ID: dkr-create-reusable-base-build-stage
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-reusable-base-build-stage"

# Step 1: Update Dockerfile with base, builder, and final stages
student_exec \
  --step-name "Update \$HOME/msb-labs/reusable-base/Dockerfile with builder and final inheriting from base" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/reusable-base/Dockerfile\"
FROM alpine:3.18.5 AS base
RUN echo \"shared=true\" > /etc/shared-env

FROM base AS builder
RUN mkdir -p /out && echo \"built-from-base\" > /out/app.txt

FROM base AS final
COPY --from=builder /out/app.txt /app/app.txt
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-reusable:1.0
student_exec \
  --step-name "Build msb-reusable:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/reusable-base\" && docker build -t msb-reusable:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/shared-env and /app/app.txt in msb-reusable:1.0
student_exec \
  --step-name "Verify /etc/shared-env and /app/app.txt in msb-reusable:1.0" \
  --cmd "docker run --rm msb-reusable:1.0 sh -c 'cat /etc/shared-env && cat /app/app.txt'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "built-from-base"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Reusable base stage inherited by builder and final stages."
