#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures BUILDPLATFORM and TARGETPLATFORM
# Module: docker-buildx-multi-platform
# Section: 03-platforms-and-cross-platform-builds
# Lab ID: dkr-configure-build-platform-and-target-platform
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-build-platform-and-target-platform"

# Step 1: Update Dockerfile with FROM --platform=$BUILDPLATFORM and platform ARGs
student_exec \
  --step-name "Update Dockerfile with BUILDPLATFORM and TARGETPLATFORM" \
  --cmd "cat <<'EOF' > \$HOME/bx-labs/plat-args/Dockerfile
FROM --platform=\$BUILDPLATFORM alpine:3.18.5
ARG BUILDPLATFORM
ARG TARGETPLATFORM
RUN echo \"\${BUILDPLATFORM}->\${TARGETPLATFORM}\" > /etc/plat-info
EOF" \
  --expect-exit-code 0

# Step 2: Build for linux/arm64 and export OCI archive
student_exec \
  --step-name "Build linux/arm64 OCI archive" \
  --cmd "cd \$HOME/bx-labs/plat-args && docker buildx build --platform linux/arm64 --output type=oci,dest=./arm64.tar ." \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BUILDPLATFORM and TARGETPLATFORM configured and built for linux/arm64."

