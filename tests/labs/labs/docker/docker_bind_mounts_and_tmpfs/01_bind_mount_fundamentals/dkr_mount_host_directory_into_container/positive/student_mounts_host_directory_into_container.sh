#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Mounts Host Directory into Container
# Module: docker-bind-mounts-and-tmpfs
# Section: 01-bind-mount-fundamentals
# Lab ID: dkr-mount-host-directory-into-container
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-mount-host-directory-into-container"

# Step 1: Inspect seeded web-src directory
student_exec \
  --step-name "Inspect $HOME/bm-labs/web-src/index.html" \
  --cmd "cat \"\$HOME/bm-labs/web-src/index.html\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "<h1>v1</h1>"

# Step 2: Run bm-web-app using --mount type=bind
student_exec \
  --step-name "Start bm-web-app using --mount type=bind" \
  --cmd "docker run -d --name bm-web-app --mount type=bind,source=\"\$HOME/bm-labs/web-src\",target=/srv/www alpine:3.18.5 sleep 1000" \
  --expect-exit-code 0

# Step 3: Self-verify /srv/www/index.html inside container
student_exec \
  --step-name "Verify /srv/www/index.html inside bm-web-app" \
  --cmd "docker exec bm-web-app cat /srv/www/index.html" \
  --expect-exit-code 0 \
  --expect-stdout-contains "<h1>v1</h1>"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host directory mounted into container."

