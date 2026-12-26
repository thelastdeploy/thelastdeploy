#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses BuildKit Bind Mount
# Module: docker-buildkit
# Section: 06-buildkit-mounts-and-execution-features
# Lab ID: dkr-use-buildkit-bind-mount
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-buildkit-bind-mount"

# Step 1: Update Dockerfile with RUN --mount=type=bind
student_exec \
  --step-name "Update \$HOME/bk-labs/bind-mount/Dockerfile with bind mount" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/bind-mount/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=bind,source=generate.sh,target=/tmp/generate.sh sh /tmp/generate.sh > /etc/generated.txt
EOF" \
  --expect-exit-code 0

# Step 2: Build bk-bind-mount:1.0
student_exec \
  --step-name "Build bk-bind-mount:1.0 image" \
  --cmd "cd \"\$HOME/bk-labs/bind-mount\" && docker build -t bk-bind-mount:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/generated.txt and absence of /tmp/generate.sh
student_exec \
  --step-name "Verify /etc/generated.txt and absence of /tmp/generate.sh" \
  --cmd "docker run --rm bk-bind-mount:1.0 sh -c 'cat /etc/generated.txt && ! test -e /tmp/generate.sh'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "generated-from-bind-mount"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit bind mount executed script without adding it to image layers."
