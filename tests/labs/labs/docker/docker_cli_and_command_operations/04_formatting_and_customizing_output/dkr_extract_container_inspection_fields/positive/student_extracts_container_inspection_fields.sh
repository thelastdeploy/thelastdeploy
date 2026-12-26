#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Extracts Container Inspection Fields
# Module: docker-cli-and-command-operations
# Section: 04-formatting-and-customizing-output
# Lab ID: dkr-extract-container-inspection-fields
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-extract-container-inspection-fields"

# Step 1: Inspect cli-inspect-target container
student_exec \
  --step-name "Inspect cli-inspect-target network and label fields" \
  --cmd "docker inspect cli-inspect-target --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}} {{.RestartCount}} {{index .Config.Labels \"tier\"}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "backend"

# Step 2: Save extracted fields to inspect_fields.txt
student_exec \
  --step-name "Write inspect_fields.txt" \
  --cmd 'mkdir -p "$HOME/docker-cli" && printf "ip=%s\nrestarts=%s\ntier=%s\n" "$(docker inspect cli-inspect-target --format "{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}")" "$(docker inspect cli-inspect-target --format "{{.RestartCount}}")" "$(docker inspect cli-inspect-target --format "{{index .Config.Labels \"tier\"}}")" > "$HOME/docker-cli/inspect_fields.txt"' \
  --expect-exit-code 0

# Step 3: Self-verify inspect_fields.txt
student_exec \
  --step-name "Verify inspect_fields.txt contents" \
  --cmd "cat \"\$HOME/docker-cli/inspect_fields.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "tier=backend"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container inspection fields extracted accurately."

