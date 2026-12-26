#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds CLI Resource Inventory
# Module: docker-cli-and-command-operations
# Section: 06-docker-cli-productivity-and-automation
# Lab ID: dkr-build-cli-resource-inventory
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-cli-resource-inventory"

# Step 1: Check resource counts via Docker CLI
student_exec \
  --step-name "Count running containers, images, and volumes" \
  --cmd "docker ps -q | wc -l && docker image ls -q | wc -l && docker volume ls -q | wc -l" \
  --expect-exit-code 0

# Step 2: Generate JSON inventory with jq
student_exec \
  --step-name "Build inventory.json using jq" \
  --cmd "mkdir -p \"\$HOME/docker-cli\" && jq -n --argjson running \"\$(docker ps -q | wc -l)\" --argjson images \"\$(docker image ls -q | wc -l)\" --argjson volumes \"\$(docker volume ls -q | wc -l)\" '{running_containers: \$running, images: \$images, volumes: \$volumes}' > \"\$HOME/docker-cli/inventory.json\"" \
  --expect-exit-code 0

# Step 3: Self-verify inventory.json
student_exec \
  --step-name "Verify inventory.json is valid JSON" \
  --cmd "jq . \"\$HOME/docker-cli/inventory.json\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "running_containers"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: CLI JSON resource inventory verified."

