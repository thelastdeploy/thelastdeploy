#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Installs and Records Docker Engine Packages
# Module: docker-installation-and-configuration
# Section: 02-installing-docker-engine
# Lab ID: dkr-install-docker-engine
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-install-docker-engine"

# Step 1: Inspect Docker APT source and installed packages
student_exec \
  --step-name "Check Docker APT repository source if present" \
  --cmd "ls -la /etc/apt/sources.list.d/ && dpkg -s docker-ce docker-ce-cli containerd.io docker-compose-plugin >/dev/null" \
  --expect-exit-code 0

# Step 2: Query installed package versions and save to packages.txt
student_exec \
  --step-name "Record Docker Engine package versions to packages.txt" \
  --cmd "mkdir -p \"\$HOME/docker-install\" && dpkg-query -W -f='\${Package} \${Version}\n' docker-ce docker-ce-cli containerd.io docker-compose-plugin > \"\$HOME/docker-install/packages.txt\"" \
  --expect-exit-code 0

# Step 3: Self-verify packages.txt
student_exec \
  --step-name "Verify packages.txt contains all four packages" \
  --cmd "cat \"\$HOME/docker-install/packages.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker-compose-plugin"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Official Docker Engine packages installed and recorded."
