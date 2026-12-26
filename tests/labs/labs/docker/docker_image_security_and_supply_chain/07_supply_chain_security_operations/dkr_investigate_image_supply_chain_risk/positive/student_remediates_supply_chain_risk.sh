#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Image Supply Chain Risk
# Module: docker-image-security-and-supply-chain
# Section: 07-supply-chain-security-operations
# Lab ID: dkr-investigate-image-supply-chain-risk
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-image-supply-chain-risk"

# Step 1: Pin base image to alpine:3.18.5 and add USER 10001:10001
student_exec \
  --step-name "Remediate Dockerfile with pinned tag and non-root USER" \
  --cmd "cat <<'EOF' > \$HOME/sc-labs/risk-audit/Dockerfile
FROM alpine:3.18.5
RUN echo \"risky-build\" > /etc/app
USER 10001:10001
EOF" \
  --expect-exit-code 0

# Step 2: Build remediated image sc-remediated:1.0
student_exec \
  --step-name "Build sc-remediated:1.0 image" \
  --cmd "docker build -t sc-remediated:1.0 \$HOME/sc-labs/risk-audit" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Supply-chain risks remediated in Dockerfile and image."

