#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Sets Container Logging Driver
# Module: docker-logging-drivers
# Section: 03-logging-driver-configuration
# Lab ID: dkr-set-container-logging-driver
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-set-container-logging-driver"

# Step 1: Configure logging.driver: local on app in compose.yaml
student_exec \
  --step-name "Configure logging.driver: local in compose.yaml" \
  --cmd "cat <<'EOF' > \$HOME/log-labs/set-drv/compose.yaml
services:
  app:
    image: alpine:3.18.5
    logging:
      driver: local
    command: [\"sh\", \"-c\", \"echo app-started; sleep infinity\"]
EOF" \
  --expect-exit-code 0

# Step 2: Start Compose stack
student_exec \
  --step-name "Start Compose stack with local logging driver" \
  --cmd "cd \$HOME/log-labs/set-drv && docker compose up -d" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service 'app' configured with local logging driver."

