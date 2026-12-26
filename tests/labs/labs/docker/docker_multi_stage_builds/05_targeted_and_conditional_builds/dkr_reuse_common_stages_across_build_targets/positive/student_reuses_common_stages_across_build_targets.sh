#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Reuses Common Stages Across Build Targets
# Module: docker-multi-stage-builds
# Section: 05-targeted-and-conditional-builds
# Lab ID: dkr-reuse-common-stages-across-build-targets
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-reuse-common-stages-across-build-targets"

# Step 1: Add api and worker target stages inheriting from deps and copying from builder
student_exec \
  --step-name "Update \$HOME/msb-labs/common-reuse/Dockerfile with api and worker targets" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/common-reuse/Dockerfile\"
FROM alpine:3.18.5 AS deps
RUN echo \"common-libs-ok\" > /etc/common-libs

FROM alpine:3.18.5 AS builder
RUN mkdir -p /out && echo \"api-bin\" > /out/api && echo \"worker-bin\" > /out/worker

FROM deps AS api
COPY --from=builder /out/api /usr/local/bin/api

FROM deps AS worker
COPY --from=builder /out/worker /usr/local/bin/worker
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-api:1.0 and msb-worker:1.0
student_exec \
  --step-name "Build msb-api:1.0 and msb-worker:1.0" \
  --cmd "cd \"\$HOME/msb-labs/common-reuse\" && docker build --target api -t msb-api:1.0 . && docker build --target worker -t msb-worker:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify common libs and binaries in both images
student_exec \
  --step-name "Verify common libs and binaries in msb-api:1.0 and msb-worker:1.0" \
  --cmd "docker run --rm msb-api:1.0 cat /usr/local/bin/api && docker run --rm msb-worker:1.0 cat /usr/local/bin/worker" \
  --expect-exit-code 0 \
  --expect-stdout-contains "worker-bin"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Common deps and builder stages reused across api and worker targets."

