#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Separates Compiler and Runtime Dependencies
# Module: docker-multi-stage-builds
# Section: 03-build-and-runtime-separation
# Lab ID: dkr-separate-compiler-and-runtime-dependencies
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-separate-compiler-and-runtime-dependencies"

# Step 1: Refactor Dockerfile into builder + runtime stages
student_exec \
  --step-name "Refactor \$HOME/msb-labs/separate-deps/Dockerfile into multi-stage build" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/separate-deps/Dockerfile\"
FROM alpine:3.18.5 AS builder
RUN mkdir -p /toolchain /build && \
    dd if=/dev/zero of=/toolchain/build-toolchain.dat bs=1M count=8 2>/dev/null && \
    echo \"runtime-artifact-v1\" > /build/app.out

FROM alpine:3.18.5
COPY --from=builder /build/app.out /app/app.out
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-separated:1.0
student_exec \
  --step-name "Build msb-separated:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/separate-deps\" && docker build -t msb-separated:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /app/app.out exists and /toolchain/build-toolchain.dat is absent
student_exec \
  --step-name "Verify /app/app.out and absence of build-toolchain.dat" \
  --cmd "docker run --rm msb-separated:1.0 sh -c 'cat /app/app.out && ! test -e /toolchain/build-toolchain.dat'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "runtime-artifact-v1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compiler/toolchain dependencies separated from runtime image."
