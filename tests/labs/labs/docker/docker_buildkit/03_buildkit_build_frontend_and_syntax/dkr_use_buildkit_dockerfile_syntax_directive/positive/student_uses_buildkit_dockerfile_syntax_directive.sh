#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses BuildKit Dockerfile Syntax Directive
# Module: docker-buildkit
# Section: 03-buildkit-build-frontend-and-syntax
# Lab ID: dkr-use-buildkit-dockerfile-syntax-directive
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-buildkit-dockerfile-syntax-directive"

# Step 1: Update Dockerfile with # syntax=docker/dockerfile:1 and COPY <<EOF
student_exec \
  --step-name "Update \$HOME/bk-labs/syntax-dir/Dockerfile with syntax directive and heredoc" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/syntax-dir/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
COPY <<EOC /etc/service.conf
mode=buildkit
EOC
EOF" \
  --expect-exit-code 0

# Step 2: Build bk-syntax:1.0
student_exec \
  --step-name "Build bk-syntax:1.0 image" \
  --cmd "cd \"\$HOME/bk-labs/syntax-dir\" && docker build -t bk-syntax:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/service.conf inside built image
student_exec \
  --step-name "Verify /etc/service.conf in bk-syntax:1.0" \
  --cmd "docker run --rm bk-syntax:1.0 cat /etc/service.conf" \
  --expect-exit-code 0 \
  --expect-stdout-contains "mode=buildkit"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Dockerfile uses # syntax=docker/dockerfile:1 and built bk-syntax:1.0."
