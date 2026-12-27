#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Forwards SSH Agent to BuildKit
# Module: docker-buildkit
# Section: 05-build-secrets-and-ssh-forwarding
# Lab ID: dkr-forward-ssh-agent-to-buildkit
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-forward-ssh-agent-to-buildkit"

# Step 1: Update Dockerfile with RUN --mount=type=ssh
student_exec \
  --step-name "Update \$HOME/bk-labs/ssh-forward/Dockerfile with --mount=type=ssh" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/ssh-forward/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=ssh test -S \"\$SSH_AUTH_SOCK\" && echo \"ssh-forwarded\" > /etc/ssh-status
EOF" \
  --expect-exit-code 0

# Step 2: Start ssh-agent and build bk-ssh:1.0 with --ssh default
student_exec \
  --step-name "Start ssh-agent and build bk-ssh:1.0 with --ssh default" \
  --cmd "cd \"\$HOME/bk-labs/ssh-forward\" && eval \"\$(ssh-agent -s)\" && docker build --ssh default -t bk-ssh:1.0 . && ssh-agent -k >/dev/null 2>&1 || true" \
  --expect-exit-code 0

# Step 3: Verify /etc/ssh-status inside bk-ssh:1.0
student_exec \
  --step-name "Verify /etc/ssh-status in bk-ssh:1.0" \
  --cmd "docker run --rm bk-ssh:1.0 cat /etc/ssh-status" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ssh-forwarded"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: SSH agent socket forwarded into BuildKit build cleanly."
