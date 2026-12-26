#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Image References
# Module: docker-registry-and-image-distribution
# Section: 02-image-naming-and-tagging
# Lab ID: dkr-inspect-image-references
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-image-references"

# Step 1: Inspect localhost:5000/team/app:1.0.0
student_exec \
  --step-name "Inspect Id and RepoTags of localhost:5000/team/app:1.0.0" \
  --cmd "docker image inspect localhost:5000/team/app:1.0.0 --format '{{.Id}} {{.RepoTags}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "localhost:5000/team/app:1.0.0"

# Step 2: Write ref_info.txt
student_exec \
  --step-name "Save image id and tag to ref_info.txt" \
  --cmd "mkdir -p \"\$HOME/reg-labs\" && printf 'id=%s\ntag=%s\n' \"\$(docker image inspect localhost:5000/team/app:1.0.0 --format '{{.Id}}')\" \"localhost:5000/team/app:1.0.0\" > \"\$HOME/reg-labs/ref_info.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify ref_info.txt
student_exec \
  --step-name "Verify ref_info.txt contents" \
  --cmd "cat \"\$HOME/reg-labs/ref_info.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "id=sha256:"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image reference and ID inspected."

