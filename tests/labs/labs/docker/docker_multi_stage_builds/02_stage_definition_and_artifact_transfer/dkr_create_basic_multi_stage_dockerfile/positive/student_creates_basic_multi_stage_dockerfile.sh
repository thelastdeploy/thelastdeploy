#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Basic Multi-Stage Dockerfile
# Module: docker-multi-stage-builds
# Section: 02-stage-definition-and-artifact-transfer
# Lab ID: dkr-create-basic-multi-stage-dockerfile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-basic-multi-stage-dockerfile"

# Step 1: Update Dockerfile with two stages copying only /build/release.txt
student_exec \
  --step-name "Update \$HOME/msb-labs/basic/Dockerfile to multi-stage build" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/basic/Dockerfile\"
FROM alpine:3.18.5 AS builder
RUN mkdir -p /build && echo \"temp-secret\" > /build/build-only.tmp && echo \"release-1.0\" > /build/release.txt

FROM alpine:3.18.5
COPY --from=builder /build/release.txt /app/release.txt
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-basic:1.0
student_exec \
  --step-name "Build msb-basic:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/basic\" && docker build -t msb-basic:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /app/release.txt and absence of /build/build-only.tmp
student_exec \
  --step-name "Verify /app/release.txt and absence of build-only.tmp" \
  --cmd "docker run --rm msb-basic:1.0 sh -c 'cat /app/release.txt && ! test -e /build/build-only.tmp'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "release-1.0"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-stage Dockerfile built msb-basic:1.0 cleanly."
