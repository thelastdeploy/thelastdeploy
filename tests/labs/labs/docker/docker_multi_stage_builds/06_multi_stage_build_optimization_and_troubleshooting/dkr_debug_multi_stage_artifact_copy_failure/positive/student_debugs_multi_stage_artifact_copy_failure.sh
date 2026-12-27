#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Multi-Stage Artifact Copy Failure
# Module: docker-multi-stage-builds
# Section: 06-multi-stage-build-optimization-and-troubleshooting
# Lab ID: dkr-debug-multi-stage-artifact-copy-failure
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-multi-stage-artifact-copy-failure"

# Step 1: Attempt build to observe COPY --from=builder failure
student_exec \
  --step-name "Observe initial COPY --from failure on \$HOME/msb-labs/debug-copy" \
  --cmd "cd \"\$HOME/msb-labs/debug-copy\" && docker build -t msb-copy-fixed:1.0 . 2>&1 || true" \
  --expect-exit-code 0 \
  --expect-stdout-contains "builder"

# Step 2: Fix stage name (compiler) and full path (/workspace/out/service.bin), then build
student_exec \
  --step-name "Fix COPY --from in Dockerfile and build msb-copy-fixed:1.0" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/debug-copy/Dockerfile\"
FROM alpine:3.18.5 AS compiler
WORKDIR /workspace
RUN mkdir -p out && echo \"fixed-artifact\" > out/service.bin

FROM alpine:3.18.5
COPY --from=compiler /workspace/out/service.bin /app/service.bin
EOF
cd \"\$HOME/msb-labs/debug-copy\" && docker build -t msb-copy-fixed:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /app/service.bin inside msb-copy-fixed:1.0
student_exec \
  --step-name "Verify /app/service.bin in msb-copy-fixed:1.0" \
  --cmd "docker run --rm msb-copy-fixed:1.0 cat /app/service.bin" \
  --expect-exit-code 0 \
  --expect-stdout-contains "fixed-artifact"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Multi-stage COPY --from failure diagnosed and fixed."

