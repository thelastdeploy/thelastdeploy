#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Rootless Deployment Checklist
# Module: docker-rootless-and-user-namespaces
# Section: 06-rootless-security-validation
# Lab ID: dkr-build-rootless-deployment-checklist
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-rootless-deployment-checklist"

# Step 1: Create executable check-rootless.sh script
student_exec \
  --step-name "Create executable check-rootless.sh script" \
  --cmd "cat <<'EOF' > \$HOME/rl-labs/rl-checklist/check-rootless.sh
#!/usr/bin/env bash
set -euo pipefail
command -v newuidmap >/dev/null 2>&1 && echo 'newuidmap=ok' || echo 'newuidmap=missing'
[ -f /etc/subuid ] && echo 'subuid=ok' || echo 'subuid=missing'
[ -f /sys/fs/cgroup/cgroup.controllers ] && echo 'cgroupv2=ok' || echo 'cgroupv2=missing'
EOF
chmod +x \$HOME/rl-labs/rl-checklist/check-rootless.sh" \
  --expect-exit-code 0

# Step 2: Execute check-rootless.sh and save output to checklist-result.txt
student_exec \
  --step-name "Run check-rootless.sh and save checklist-result.txt" \
  --cmd "\$HOME/rl-labs/rl-checklist/check-rootless.sh > \$HOME/rl-labs/rl-checklist/checklist-result.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Rootless deployment checklist script created and executed."

