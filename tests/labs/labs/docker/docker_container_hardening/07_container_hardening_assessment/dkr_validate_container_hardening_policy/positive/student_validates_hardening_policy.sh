#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Validates Container Hardening Policy
# Module: docker-container-hardening
# Section: 07-container-hardening-assessment
# Lab ID: dkr-validate-container-hardening-policy
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-validate-container-hardening-policy"

# Step 1: Create executable validate-hardening.sh policy validator script
student_exec \
  --step-name "Create executable validate-hardening.sh script" \
  --cmd "cat <<'EOF' > \$HOME/hrd-labs/pol-val/validate-hardening.sh
#!/usr/bin/env bash
set -euo pipefail
CNAME=\"\$1\"
PRIV=\$(docker inspect --format '{{.HostConfig.Privileged}}' \"\$CNAME\")
RO=\$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' \"\$CNAME\")
USR=\$(docker inspect --format '{{.Config.User}}' \"\$CNAME\")
DROP=\$(docker inspect --format '{{.HostConfig.CapDrop}}' \"\$CNAME\")
if [ \"\$PRIV\" = \"false\" ] && [ \"\$RO\" = \"true\" ] && [ -n \"\$USR\" ] && [[ \"\$DROP\" == *\"ALL\"* ]]; then
  exit 0
fi
exit 1
EOF
chmod +x \$HOME/hrd-labs/pol-val/validate-hardening.sh" \
  --expect-exit-code 0

# Step 2: Test validate-hardening.sh against hrd-pol-pass
student_exec \
  --step-name "Test validate-hardening.sh on hrd-pol-pass" \
  --cmd "\$HOME/hrd-labs/pol-val/validate-hardening.sh hrd-pol-pass" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container hardening policy validator verified."

