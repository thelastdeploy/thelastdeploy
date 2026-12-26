#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Bind Mount Obscuring
# Module: docker-bind-mounts-and-tmpfs
# Section: 02-bind-mount-options-and-behavior
# Lab ID: dkr-investigate-bind-mount-obscuring
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-bind-mount-obscuring"

# Step 1: Inspect host directory and run bm-obscure-app with bind mount
student_exec \
  --step-name "Check $HOME/bm-labs/obscure/host.txt" \
  --cmd "cat \"\$HOME/bm-labs/obscure/host.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host-file"

student_exec \
  --step-name "Run bm-obscure-app bind-mounting $HOME/bm-labs/obscure at /opt/app" \
  --cmd "docker run -d --name bm-obscure-app -v \"\$HOME/bm-labs/obscure:/opt/app\" bm-obscure-img:1.0 sleep 1000" \
  --expect-exit-code 0

# Step 2: Inspect /opt/app inside container and record obscuring result
student_exec \
  --step-name "Inspect /opt/app inside bm-obscure-app" \
  --cmd "docker exec bm-obscure-app ls -la /opt/app" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host.txt"

student_exec \
  --step-name "Record obscuring result to obscure_result.txt" \
  --cmd "printf 'orig_visible=no\nhost_visible=yes\n' > \"\$HOME/bm-labs/obscure_result.txt\"" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Bind mount obscuring behavior observed and recorded."

