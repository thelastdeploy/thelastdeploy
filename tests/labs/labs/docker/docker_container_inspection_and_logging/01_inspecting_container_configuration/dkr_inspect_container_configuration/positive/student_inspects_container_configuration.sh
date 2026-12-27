#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Container Configuration
# Module: docker-container-inspection-and-logging
# Section: 01-inspecting-container-configuration
# Lab ID: dkr-inspect-container-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-container-configuration"

# Step 1: Inspect insp-cfg-app image, env, and labels
student_exec \
  --step-name "Inspect insp-cfg-app Config" \
  --cmd "docker inspect insp-cfg-app --format '{{.Config.Image}} {{index .Config.Labels \"owner\"}}' && docker inspect insp-cfg-app --format '{{range .Config.Env}}{{println .}}{{end}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "APP_PORT=8080"

# Step 2: Save extracted fields to cfg_info.txt
student_exec \
  --step-name "Write cfg_info.txt" \
  --cmd "mkdir -p \"\$HOME/insp-labs\" && IMG=\$(docker inspect insp-cfg-app --format '{{.Config.Image}}') && PORT=\$(docker inspect insp-cfg-app --format '{{range .Config.Env}}{{println .}}{{end}}' | grep '^APP_PORT=' | cut -d= -f2) && OWNER=\$(docker inspect insp-cfg-app --format '{{index .Config.Labels \"owner\"}}') && printf 'image=%s\napp_port=%s\nowner=%s\n' \"\$IMG\" \"\$PORT\" \"\$OWNER\" > \"\$HOME/insp-labs/cfg_info.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify cfg_info.txt
student_exec \
  --step-name "Verify cfg_info.txt contents" \
  --cmd "cat \"\$HOME/insp-labs/cfg_info.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "owner=sre"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container configuration inspected accurately."

