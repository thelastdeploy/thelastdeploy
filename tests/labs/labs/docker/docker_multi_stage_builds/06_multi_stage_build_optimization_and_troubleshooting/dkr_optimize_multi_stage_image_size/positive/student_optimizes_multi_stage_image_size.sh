#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Optimizes Multi-Stage Image Size
# Module: docker-multi-stage-builds
# Section: 06-multi-stage-build-optimization-and-troubleshooting
# Lab ID: dkr-optimize-multi-stage-image-size
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-optimize-multi-stage-image-size"

# Step 1: Update Dockerfile to copy only /build/dist/service.bin
student_exec \
  --step-name "Update \$HOME/msb-labs/optimize-size/Dockerfile to copy only /build/dist/service.bin" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/optimize-size/Dockerfile\"
FROM alpine:3.18.5 AS builder
RUN mkdir -p /build/dist && \
    dd if=/dev/zero of=/build/raw-assets.dat bs=1M count=15 2>/dev/null && \
    echo \"slim-service-v1\" > /build/dist/service.bin

FROM alpine:3.18.5
COPY --from=builder /build/dist/service.bin /app/service.bin
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-slim:1.0
student_exec \
  --step-name "Build msb-slim:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/optimize-size\" && docker build -t msb-slim:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify image size is under 15 MB and /app/service.bin is present
student_exec \
  --step-name "Verify msb-slim:1.0 size and /app/service.bin" \
  --cmd "test \"\$(docker image inspect --format '{{.Size}}' msb-slim:1.0)\" -lt 15728640 && docker run --rm msb-slim:1.0 cat /app/service.bin" \
  --expect-exit-code 0 \
  --expect-stdout-contains "slim-service-v1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Final image size optimized"

