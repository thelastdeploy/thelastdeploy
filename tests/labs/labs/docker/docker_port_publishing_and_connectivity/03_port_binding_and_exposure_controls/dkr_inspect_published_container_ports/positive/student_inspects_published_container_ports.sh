#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Published Container Ports
# Module: docker-port-publishing-and-connectivity
# Section: 03-port-binding-and-exposure-controls
# Lab ID: dkr-inspect-published-container-ports
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-published-container-ports"

# Step 1: Inspect port mapping via docker port
student_exec \
  --step-name "Inspect published ports for port-inspect-target" \
  --cmd "docker port port-inspect-target" \
  --expect-exit-code 0 \
  --expect-stdout-contains "8088"

# Step 2: Record HostIp, HostPort, and container port to port_map.txt
student_exec \
  --step-name "Write port mapping details to \$HOME/port-labs/port_map.txt" \
  --cmd "mkdir -p \"\$HOME/port-labs\" && printf 'host_ip=%s\nhost_port=%s\ncontainer_port=80/tcp\n' \"\$(docker inspect port-inspect-target --format '{{(index (index .NetworkSettings.Ports \"80/tcp\") 0).HostIp}}')\" \"\$(docker inspect port-inspect-target --format '{{(index (index .NetworkSettings.Ports \"80/tcp\") 0).HostPort}}')\" > \"\$HOME/port-labs/port_map.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify file contents
student_exec \
  --step-name "Verify port_map.txt" \
  --cmd "cat \"\$HOME/port-labs/port_map.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host_ip=127.0.0.1"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Published container port mapping inspected."

