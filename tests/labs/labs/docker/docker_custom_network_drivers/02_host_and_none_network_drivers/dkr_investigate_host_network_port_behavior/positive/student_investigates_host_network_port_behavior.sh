#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Host Network Port Behavior
# Module: docker-custom-network-drivers
# Section: 02-host-and-none-network-drivers
# Lab ID: dkr-investigate-host-network-port-behavior
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-host-network-port-behavior"

# Step 1: Run drv-host-nc with --network host
student_exec \
  --step-name "Run drv-host-nc with --network host listening on port 8095" \
  --cmd "docker run -d --name drv-host-nc --network host alpine:3.18.5 sh -c 'while true; do nc -l -p 8095; done' && sleep 1" \
  --expect-exit-code 0

# Step 2: Verify NetworkSettings.Ports is empty and 127.0.0.1:8095 is reachable, then record findings
student_exec \
  --step-name "Check NetworkSettings.Ports and TCP reachability on 127.0.0.1:8095" \
  --cmd "mkdir -p \"\$HOME/drv-labs\" && PORTS=\$(docker inspect drv-host-nc --format '{{json .NetworkSettings.Ports}}') && { if [ \"\$PORTS\" = \"{}\" ] || [ \"\$PORTS\" = \"null\" ]; then echo port_mapping_used=no; else echo port_mapping_used=yes; fi; if timeout 2 bash -c '</dev/tcp/127.0.0.1/8095' 2>/dev/null; then echo host_port_reachable=yes; else echo host_port_reachable=no; fi; } > \"\$HOME/drv-labs/host_ports.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify host_ports.txt
student_exec \
  --step-name "Verify host_ports.txt contents" \
  --cmd "cat \"\$HOME/drv-labs/host_ports.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "host_port_reachable=yes"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Host network port behavior verified."

