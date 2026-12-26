#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Docker Socket Permissions
# Module: docker-installation-and-configuration
# Section: 05-docker-user-access-and-permissions
# Lab ID: dkr-investigate-docker-socket-permissions
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-docker-socket-permissions"

# Step 1: Inspect /var/run/docker.sock permissions and ownership
student_exec \
  --step-name "Inspect /var/run/docker.sock with stat" \
  --cmd "stat -c '%a %U:%G' /var/run/docker.sock" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker"

# Step 2: Save perms and owner to socket_perms.txt
student_exec \
  --step-name "Write socket_perms.txt" \
  --cmd 'mkdir -p "$HOME/docker-install" && printf "perms=%s\nowner=%s\n" "$(stat -c "%a" /var/run/docker.sock)" "$(stat -c "%U:%G" /var/run/docker.sock)" > "$HOME/docker-install/socket_perms.txt"' \
  --expect-exit-code 0

# Step 3: Self-verify socket_perms.txt
student_exec \
  --step-name "Verify socket_perms.txt contents" \
  --cmd "cat \"\$HOME/docker-install/socket_perms.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "perms="

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: /var/run/docker.sock permissions and ownership verified."
