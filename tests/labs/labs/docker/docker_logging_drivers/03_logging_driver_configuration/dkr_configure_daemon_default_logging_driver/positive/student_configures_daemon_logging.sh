#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Daemon Default Logging Driver
# Module: docker-logging-drivers
# Section: 03-logging-driver-configuration
# Lab ID: dkr-configure-daemon-default-logging-driver
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-daemon-default-logging-driver"

# Step 1: Configure staged daemon.json with local driver and log-opts
student_exec \
  --step-name "Configure staged daemon.json default logging driver" \
  --cmd "cat <<'EOF' > \$HOME/log-labs/daemon-cfg/daemon.json
{
  \"log-driver\": \"local\",
  \"log-opts\": {
    \"max-size\": \"10m\",
    \"max-file\": \"3\"
  }
}
EOF" \
  --expect-exit-code 0

# Step 2: Validate JSON syntax with jq
student_exec \
  --step-name "Validate daemon.json with jq" \
  --cmd "jq -e '.[\"log-driver\"] == \"local\"' \$HOME/log-labs/daemon-cfg/daemon.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Staged daemon.json default logging driver configured."

