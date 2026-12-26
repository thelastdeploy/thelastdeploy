#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose Volume Lifecycle
# Module: docker-compose-storage
# Section: 03-volume-naming-and-lifecycle
# Lab ID: dkr-investigate-compose-volume-lifecycle
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-volume-lifecycle"

# Step 1: Test down vs down -v and record lifecycle behavior
student_exec \
  --step-name "Test docker compose down vs down -v and write lifecycle.txt" \
  --cmd "cd \"\$HOME/cs-labs/life\" && docker compose down && { if docker volume inspect cs-life_tmp-vol >/dev/null 2>&1; then echo down_removes_managed=no; else echo down_removes_managed=yes; fi; } > \"\$HOME/cs-labs/lifecycle.txt\" && docker compose up -d && docker compose down -v && { if docker volume inspect cs-life_tmp-vol >/dev/null 2>&1; then echo down_v_removes_managed=no; else echo down_v_removes_managed=yes; fi; if docker volume inspect cs-life-ext-keep >/dev/null 2>&1; then echo down_v_removes_external=no; else echo down_v_removes_external=yes; fi; } >> \"\$HOME/cs-labs/lifecycle.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify lifecycle.txt
student_exec \
  --step-name "Verify lifecycle.txt contents" \
  --cmd "cat \"\$HOME/cs-labs/lifecycle.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "down_v_removes_managed=yes"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose volume lifecycle behavior verified."

