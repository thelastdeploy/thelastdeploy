#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose File Compatibility
# Module: docker-compose-files-and-overrides
# Section: 07-compose-configuration-maintenance
# Lab ID: dkr-investigate-compose-file-compatibility
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-file-compatibility"

# Step 1: Run docker compose config in $HOME/cmp-labs/compat to observe precedence
student_exec \
  --step-name "Inspect Compose file precedence in \$HOME/cmp-labs/compat" \
  --cmd "cd \"\$HOME/cmp-labs/compat\" && docker compose config 2>&1" \
  --expect-exit-code 0 \
  --expect-stdout-contains "preferred"

# Step 2: Record findings to compat_report.txt
student_exec \
  --step-name "Write findings to \$HOME/cmp-labs/compat_report.txt" \
  --cmd "cd \"\$HOME/cmp-labs/compat\" && { if docker compose config --services 2>/dev/null | grep -qx preferred; then echo preferred_file=compose.yaml; else echo preferred_file=docker-compose.yml; fi; echo version_field_required=no; } > \"\$HOME/cmp-labs/compat_report.txt\"" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose file compatibility and precedence verified."

