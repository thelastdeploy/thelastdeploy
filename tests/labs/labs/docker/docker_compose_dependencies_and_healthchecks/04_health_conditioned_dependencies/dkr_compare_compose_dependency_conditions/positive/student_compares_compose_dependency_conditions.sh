#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Compares Compose Dependency Conditions
# Module: docker-compose-dependencies-and-healthchecks
# Section: 04-health-conditioned-dependencies
# Lab ID: dkr-compare-compose-dependency-conditions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-compare-compose-dependency-conditions"

# Step 1: Write conditions_matrix.txt mapping each startup requirement
student_exec \
  --step-name "Write Compose dependency conditions matrix to \$HOME/cdh-labs/conditions_matrix.txt" \
  --cmd "mkdir -p \"\$HOME/cdh-labs\" && cat <<'EOF' > \"\$HOME/cdh-labs/conditions_matrix.txt\"
waits_for_container_start=service_started
waits_for_healthcheck=service_healthy
waits_for_exit_zero=service_completed_successfully
EOF" \
  --expect-exit-code 0

# Step 2: Self-verify conditions_matrix.txt
student_exec \
  --step-name "Verify conditions_matrix.txt contents" \
  --cmd "cat \"\$HOME/cdh-labs/conditions_matrix.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "service_completed_successfully"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose dependency conditions compared accurately."

