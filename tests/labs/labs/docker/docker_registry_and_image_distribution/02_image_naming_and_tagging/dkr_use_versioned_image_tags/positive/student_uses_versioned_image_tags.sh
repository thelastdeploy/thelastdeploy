#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses Versioned Image Tags
# Module: docker-registry-and-image-distribution
# Section: 02-image-naming-and-tagging
# Lab ID: dkr-use-versioned-image-tags
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-versioned-image-tags"

# Step 1: Check reg-svc:latest exists
student_exec \
  --step-name "Check reg-svc:latest is present" \
  --cmd "docker images reg-svc" \
  --expect-exit-code 0 \
  --expect-stdout-contains "latest"

# Step 2: Add versioned tags and remove :latest
student_exec \
  --step-name "Tag reg-svc:latest as 1.2.0 and 1.2" \
  --cmd "docker tag reg-svc:latest reg-svc:1.2.0 && docker tag reg-svc:latest reg-svc:1.2" \
  --expect-exit-code 0

student_exec \
  --step-name "Remove reg-svc:latest tag" \
  --cmd "docker rmi reg-svc:latest" \
  --expect-exit-code 0

# Step 3: Self-verify versioned tags
student_exec \
  --step-name "Verify reg-svc versioned tags remain" \
  --cmd "docker images reg-svc --format '{{.Tag}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "1.2.0"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Versioned image tags created and :latest removed."

