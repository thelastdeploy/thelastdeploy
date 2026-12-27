#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Daemon Configuration
# Module: docker-engine-architecture
# Section: 03-docker-daemon-and-engine
# Lab ID: dkr-investigate-daemon-configuration
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-daemon-configuration"

# Step 1: Inspect /etc/docker/daemon.json
student_exec \
  --step-name "Inspect /etc/docker/daemon.json" \
  --cmd "cat /etc/docker/daemon.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "log-driver"

# Step 2: Extract log-driver and max-size using jq
student_exec \
  --step-name "Write daemon_config.txt from daemon.json" \
  --cmd "mkdir -p \"\$HOME/docker-arch\" && printf 'log_driver=%s\nmax_size=%s\n' \"\$(jq -r '.[\"log-driver\"]' /etc/docker/daemon.json)\" \"\$(jq -r '.[\"log-opts\"][\"max-size\"]' /etc/docker/daemon.json)\" > \"\$HOME/docker-arch/daemon_config.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify daemon_config.txt
student_exec \
  --step-name "Verify daemon_config.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/daemon_config.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "log_driver=json-file"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Daemon configuration values verified."
