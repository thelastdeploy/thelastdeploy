#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Image Digests
# Module: docker-registry-and-image-distribution
# Section: 05-image-digests-and-distribution
# Lab ID: dkr-inspect-image-digests
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-image-digests"

# Step 1: Inspect RepoDigests of localhost:5000/dist/alpine:1.0
student_exec \
  --step-name "Inspect RepoDigests of localhost:5000/dist/alpine:1.0" \
  --cmd "docker image inspect localhost:5000/dist/alpine:1.0 --format '{{range .RepoDigests}}{{println .}}{{end}}' | grep '^localhost:5000/dist/alpine@' | head -n1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5000/dist/alpine@sha256:"

# Step 2: Save RepoDigest to image_digest.txt
student_exec \
  --step-name "Save RepoDigest to image_digest.txt" \
  --cmd "mkdir -p \"\$HOME/reg-labs\" && docker image inspect localhost:5000/dist/alpine:1.0 --format '{{range .RepoDigests}}{{println .}}{{end}}' | grep '^localhost:5000/dist/alpine@' | head -n1 > \"\$HOME/reg-labs/image_digest.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify image_digest.txt
student_exec \
  --step-name "Verify image_digest.txt contents" \
  --cmd "cat \"\$HOME/reg-labs/image_digest.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "@sha256:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image RepoDigest inspected and recorded."

