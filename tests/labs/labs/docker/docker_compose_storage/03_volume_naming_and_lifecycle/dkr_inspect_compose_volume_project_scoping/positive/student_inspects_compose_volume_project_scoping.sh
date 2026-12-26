#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Compose Volume Project Scoping
# Module: docker-compose-storage
# Section: 03-volume-naming-and-lifecycle
# Lab ID: dkr-inspect-compose-volume-project-scoping
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-compose-volume-project-scoping"

# Step 1: Inspect cs-scope_cache-vol and record name and project label
student_exec \
  --step-name "Inspect cs-scope_cache-vol and write scope_vol.txt" \
  --cmd "printf 'volume_name=%s\nproject_label=%s\n' \"\$(docker volume inspect cs-scope_cache-vol --format '{{.Name}}')\" \"\$(docker volume inspect cs-scope_cache-vol --format '{{index .Labels \"com.docker.compose.project\"}}')\" > \"\$HOME/cs-labs/scope_vol.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify scope_vol.txt
student_exec \
  --step-name "Verify scope_vol.txt contents" \
  --cmd "cat \"\$HOME/cs-labs/scope_vol.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "volume_name=cs-scope_cache-vol"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Project-scoped volume naming inspected."

