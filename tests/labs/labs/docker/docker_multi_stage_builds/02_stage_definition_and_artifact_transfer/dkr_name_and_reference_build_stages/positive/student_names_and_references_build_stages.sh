#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Names and References Build Stages
# Module: docker-multi-stage-builds
# Section: 02-stage-definition-and-artifact-transfer
# Lab ID: dkr-name-and-reference-build-stages
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-name-and-reference-build-stages"

# Step 1: Update Dockerfile with named stages compiler and runner
student_exec \
  --step-name "Update \$HOME/msb-labs/named/Dockerfile with compiler and runner stages" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/named/Dockerfile\"
FROM alpine:3.18.5 AS compiler
RUN mkdir -p /out && echo \"compiled-ok\" > /out/artifact.txt

FROM alpine:3.18.5 AS runner
COPY --from=compiler /out/artifact.txt /srv/artifact.txt
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-named:1.0
student_exec \
  --step-name "Build msb-named:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/named\" && docker build -t msb-named:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /srv/artifact.txt inside msb-named:1.0
student_exec \
  --step-name "Verify /srv/artifact.txt in msb-named:1.0" \
  --cmd "docker run --rm msb-named:1.0 cat /srv/artifact.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "compiled-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Named stages 'compiler' and 'runner' verified."
