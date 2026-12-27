#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Uses Docker Command Options
# Module: docker-cli-and-command-operations
# Section: 02-working-with-docker-resource-commands
# Lab ID: dkr-use-docker-command-options
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-use-docker-command-options"

# Step 1: Check available images
student_exec \
  --step-name "Check available images" \
  --cmd "docker image ls" \
  --expect-exit-code 0 \
  --expect-stdout-contains "IMAGE"

# Step 2: Run cli-opts-app with env, label, restart policy, and hostname
student_exec \
  --step-name "Run cli-opts-app with required options" \
  --cmd "docker container run -d --name cli-opts-app -e APP_ENV=staging -l team=platform --restart unless-stopped -h worker-01 alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify configured container options
student_exec \
  --step-name "Inspect cli-opts-app configuration" \
  --cmd "docker inspect cli-opts-app --format '{{.Config.Hostname}} {{.HostConfig.RestartPolicy.Name}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "worker-01 unless-stopped"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: All docker run options verified."

