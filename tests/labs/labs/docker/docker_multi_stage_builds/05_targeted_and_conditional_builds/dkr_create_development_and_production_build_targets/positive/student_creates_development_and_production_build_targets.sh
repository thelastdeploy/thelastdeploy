#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Development and Production Build Targets
# Module: docker-multi-stage-builds
# Section: 05-targeted-and-conditional-builds
# Lab ID: dkr-create-development-and-production-build-targets
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-development-and-production-build-targets"

# Step 1: Add dev and prod target stages to Dockerfile
student_exec \
  --step-name "Update \$HOME/msb-labs/dev-prod/Dockerfile with dev and prod targets" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/dev-prod/Dockerfile\"
FROM alpine:3.18.5 AS base
RUN echo \"core-app\" > /etc/core

FROM base AS dev
ENV APP_MODE=development
RUN echo \"debug\" > /etc/dev-debug

FROM base AS prod
ENV APP_MODE=production
EOF" \
  --expect-exit-code 0

# Step 2: Build both msb-app:dev and msb-app:prod
student_exec \
  --step-name "Build msb-app:dev and msb-app:prod targets" \
  --cmd "cd \"\$HOME/msb-labs/dev-prod\" && docker build --target dev -t msb-app:dev . && docker build --target prod -t msb-app:prod ." \
  --expect-exit-code 0

# Step 3: Verify APP_MODE in both images
student_exec \
  --step-name "Verify APP_MODE in msb-app:dev and msb-app:prod" \
  --cmd "docker run --rm msb-app:dev printenv APP_MODE && docker run --rm msb-app:prod printenv APP_MODE" \
  --expect-exit-code 0 \
  --expect-stdout-contains "production"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Development and production target images built from one Dockerfile."

