#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Buildx Platform Build Failure
# Module: docker-buildx-multi-platform
# Section: 07-buildx-cache-and-troubleshooting
# Lab ID: dkr-debug-buildx-platform-build-failure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-buildx-platform-build-failure"

# Step 1: Fix Dockerfile by declaring ARG TARGETPLATFORM
student_exec \
  --step-name "Fix Dockerfile with ARG TARGETPLATFORM" \
  --cmd "cat <<'EOF' > \$HOME/bx-labs/debug-plat/Dockerfile
FROM --platform=\$BUILDPLATFORM alpine:3.18.5
ARG TARGETPLATFORM
RUN test -n \"\$TARGETPLATFORM\" && echo \"\$TARGETPLATFORM\" > /etc/arch
EOF" \
  --expect-exit-code 0

# Step 2: Build multi-platform OCI archive out.tar
student_exec \
  --step-name "Build multi-platform OCI archive out.tar" \
  --cmd "cd \$HOME/bx-labs/debug-plat && docker buildx build --platform linux/amd64,linux/arm64 --output type=oci,dest=./out.tar ." \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Buildx platform build failure fixed and exported."

