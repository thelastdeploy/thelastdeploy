#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Passes Build Secret to BuildKit
# Module: docker-buildkit
# Section: 05-build-secrets-and-ssh-forwarding
# Lab ID: dkr-pass-build-secret-to-buildkit
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-pass-build-secret-to-buildkit"

# Step 1: Build bk-secret-pass:1.0 passing dummy_token.txt as id=repo_token
student_exec \
  --step-name "Build bk-secret-pass:1.0 with --secret id=repo_token,src=./dummy_token.txt" \
  --cmd "cd \"\$HOME/bk-labs/pass-secret\" && docker build --secret id=repo_token,src=./dummy_token.txt -t bk-secret-pass:1.0 ." \
  --expect-exit-code 0

# Step 2: Verify /etc/token-status and confirm secret did not leak
student_exec \
  --step-name "Verify /etc/token-status and absence of /run/secrets/repo_token" \
  --cmd "docker run --rm bk-secret-pass:1.0 sh -c 'cat /etc/token-status && ! test -e /run/secrets/repo_token'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "token-present"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: BuildKit secret passed ephemerally without leaking into image layers."
