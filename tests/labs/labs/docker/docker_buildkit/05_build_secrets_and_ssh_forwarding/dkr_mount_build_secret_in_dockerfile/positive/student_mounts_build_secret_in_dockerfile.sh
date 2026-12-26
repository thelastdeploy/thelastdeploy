#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Mounts Build Secret in Dockerfile
# Module: docker-buildkit
# Section: 05-build-secrets-and-ssh-forwarding
# Lab ID: dkr-mount-build-secret-in-dockerfile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-mount-build-secret-in-dockerfile"

# Step 1: Update Dockerfile to mount id=npm_auth at /tmp/npm_auth
student_exec \
  --step-name "Update \$HOME/bk-labs/mount-secret/Dockerfile with custom secret target" \
  --cmd "cat <<'EOF' > \"\$HOME/bk-labs/mount-secret/Dockerfile\"
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN --mount=type=secret,id=npm_auth,target=/tmp/npm_auth wc -c < /tmp/npm_auth > /etc/secret-len
EOF" \
  --expect-exit-code 0

# Step 2: Build bk-secret-mount:1.0 passing npm.secret
student_exec \
  --step-name "Build bk-secret-mount:1.0 with --secret id=npm_auth,src=./npm.secret" \
  --cmd "cd \"\$HOME/bk-labs/mount-secret\" && docker build --secret id=npm_auth,src=./npm.secret -t bk-secret-mount:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify /etc/secret-len is 14 and /tmp/npm_auth is absent
student_exec \
  --step-name "Verify /etc/secret-len and absence of /tmp/npm_auth" \
  --cmd "docker run --rm bk-secret-mount:1.0 sh -c 'cat /etc/secret-len && ! test -e /tmp/npm_auth'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "14"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit secret mounted at custom target and consumed safely."
