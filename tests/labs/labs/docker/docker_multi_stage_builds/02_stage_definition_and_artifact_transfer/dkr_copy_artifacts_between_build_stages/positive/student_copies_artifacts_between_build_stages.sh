#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Copies Artifacts Between Build Stages
# Module: docker-multi-stage-builds
# Section: 02-stage-definition-and-artifact-transfer
# Lab ID: dkr-copy-artifacts-between-build-stages
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-copy-artifacts-between-build-stages"

# Step 1: Update final stage in Dockerfile to copy from backend and frontend
student_exec \
  --step-name "Update \$HOME/msb-labs/transfer/Dockerfile to copy backend and frontend artifacts" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/transfer/Dockerfile\"
FROM alpine:3.18.5 AS backend
RUN mkdir -p /out && echo \"api-binary\" > /out/api.bin

FROM alpine:3.18.5 AS frontend
RUN mkdir -p /dist && echo \"<h1>frontend</h1>\" > /dist/index.html

FROM alpine:3.18.5 AS final
COPY --from=backend /out/api.bin /app/api.bin
COPY --from=frontend /dist/index.html /app/public/index.html
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-transfer:1.0
student_exec \
  --step-name "Build msb-transfer:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/transfer\" && docker build -t msb-transfer:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify both copied artifacts in msb-transfer:1.0
student_exec \
  --step-name "Verify /app/api.bin and /app/public/index.html in msb-transfer:1.0" \
  --cmd "docker run --rm msb-transfer:1.0 sh -c 'cat /app/api.bin && cat /app/public/index.html'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "<h1>frontend</h1>"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Artifacts copied from both backend and frontend stages."
