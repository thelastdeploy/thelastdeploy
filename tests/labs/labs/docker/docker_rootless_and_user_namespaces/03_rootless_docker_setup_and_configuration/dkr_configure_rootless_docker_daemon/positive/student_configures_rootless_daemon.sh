#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures Rootless Docker Daemon
# Module: docker-rootless-and-user-namespaces
# Section: 03-rootless-docker-setup-and-configuration
# Lab ID: dkr-configure-rootless-docker-daemon
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-rootless-docker-daemon"

# Step 1: Configure staged ~/.config/docker/daemon.json
student_exec \
  --step-name "Configure staged rootless daemon.json" \
  --cmd "cat <<'EOF' > \$HOME/rl-labs/rootless-cfg/.config/docker/daemon.json
{
  \"storage-driver\": \"overlay2\",
  \"log-driver\": \"json-file\",
  \"data-root\": \"/home/dev/.local/share/docker\"
}
EOF" \
  --expect-exit-code 0

# Step 2: Validate JSON with jq
student_exec \
  --step-name "Validate rootless daemon.json with jq" \
  --cmd "jq -r '.[\"storage-driver\"]' \$HOME/rl-labs/rootless-cfg/.config/docker/daemon.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "overlay2"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Staged rootless daemon.json configured."
