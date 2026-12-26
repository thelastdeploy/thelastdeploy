#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses BuildKit-Specific Dockerfile Instructions
# Module: docker-buildkit
# Section: 03-buildkit-build-frontend-and-syntax
# Lab ID: dkr-use-buildkit-specific-dockerfile-instructions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-buildkit-specific-dockerfile-instructions"

# Step 1: Update Dockerfile with COPY --chmod=0755 and RUN <<EOF
student_exec \
  --step-name "Update \$HOME/bk-labs/bk-instr/Dockerfile with COPY --chmod=0755 and RUN <<EOF" \
  --cmd "cat <<'OUTER' > \"\$HOME/bk-labs/bk-instr/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
COPY --chmod=0755 run.sh /usr/local/bin/run.sh
RUN <<EOF
echo \"heredoc-ok\" > /etc/heredoc.txt
EOF
OUTER" \
  --expect-exit-code 0

# Step 2: Build bk-instr:1.0
student_exec \
  --step-name "Build bk-instr:1.0 image" \
  --cmd "cd \"\$HOME/bk-labs/bk-instr\" && docker build -t bk-instr:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify executable run.sh and /etc/heredoc.txt
student_exec \
  --step-name "Verify /usr/local/bin/run.sh and /etc/heredoc.txt in bk-instr:1.0" \
  --cmd "docker run --rm bk-instr:1.0 sh -c '/usr/local/bin/run.sh && cat /etc/heredoc.txt'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "heredoc-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit COPY --chmod and RUN heredoc instructions verified."
