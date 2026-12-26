#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects User Namespace Configuration
# Module: docker-rootless-and-user-namespaces
# Section: 02-user-namespace-remapping
# Lab ID: dkr-inspect-user-namespace-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-user-namespace-configuration"

# Step 1: Inspect SecurityOptions and record userns-enabled status
student_exec \
  --step-name "Record SecurityOptions and userns status to userns-report.txt" \
  --cmd "SECOPTS=\$(docker info --format '{{.SecurityOptions}}')
echo \"\$SECOPTS\" > \$HOME/rl-labs/userns-inspect/userns-report.txt
if [[ \"\$SECOPTS\" == *\"name=userns\"* ]]; then
  echo 'userns-enabled=true' >> \$HOME/rl-labs/userns-inspect/userns-report.txt
else
  echo 'userns-enabled=false' >> \$HOME/rl-labs/userns-inspect/userns-report.txt
fi" \
  --expect-exit-code 0

# Step 2: Verify userns-report.txt contents
student_exec \
  --step-name "Verify userns-report.txt contents" \
  --cmd "cat \$HOME/rl-labs/userns-inspect/userns-report.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "userns-enabled="

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: User namespace configuration inspected and recorded."
