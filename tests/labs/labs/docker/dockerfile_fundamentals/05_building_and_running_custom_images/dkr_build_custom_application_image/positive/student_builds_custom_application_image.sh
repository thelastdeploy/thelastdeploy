#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Custom Application Image
# Module: dockerfile-fundamentals
# Section: 05-building-and-running-custom-images
# Lab ID: dkr-build-custom-application-image
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-custom-application-image"

# Step 1: Inspect seeded start.sh script
student_exec \
  --step-name "Inspect seeded start.sh script" \
  --cmd "cat \"\$HOME/df-labs/app/start.sh\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app-started:"

# Step 2: Write Dockerfile and build df-custom-app:1.0
student_exec \
  --step-name "Write Dockerfile packaging start.sh" \
  --cmd "printf 'FROM alpine:3.18.5\nCOPY start.sh /usr/local/bin/start.sh\nRUN chmod +x /usr/local/bin/start.sh\nENTRYPOINT [\"/usr/local/bin/start.sh\"]\nCMD [\"prod\"]\n' > \"\$HOME/df-labs/app/Dockerfile\"" \
  --expect-exit-code 0

student_exec \
  --step-name "Build image df-custom-app:1.0" \
  --cmd "docker build -t df-custom-app:1.0 \"\$HOME/df-labs/app\"" \
  --expect-exit-code 0

# Step 3: Self-verify built image output
student_exec \
  --step-name "Run df-custom-app:1.0 container" \
  --cmd "docker run --rm df-custom-app:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "app-started:prod"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Custom application image built and verified."

