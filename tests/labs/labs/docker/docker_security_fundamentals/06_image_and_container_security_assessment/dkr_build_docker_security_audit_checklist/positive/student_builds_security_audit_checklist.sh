#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Docker Security Audit Checklist
# Module: docker-security-fundamentals
# Section: 06-image-and-container-security-assessment
# Lab ID: dkr-build-docker-security-audit-checklist
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-docker-security-audit-checklist"

# Step 1: Create executable audit.sh script
student_exec \
  --step-name "Create executable audit.sh checklist script" \
  --cmd "cat <<'EOF' > \$HOME/sec-labs/checklist/audit.sh
#!/usr/bin/env bash
set -euo pipefail
CNAME=\"\$1\"
PRIV=\$(docker inspect --format '{{.HostConfig.Privileged}}' \"\$CNAME\")
RO=\$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' \"\$CNAME\")
if [ \"\$PRIV\" = \"false\" ] && [ \"\$RO\" = \"true\" ]; then
  exit 0
fi
exit 1
EOF
chmod +x \$HOME/sec-labs/checklist/audit.sh" \
  --expect-exit-code 0

# Step 2: Test audit.sh on sec-pass
student_exec \
  --step-name "Test audit.sh on sec-pass" \
  --cmd "\$HOME/sec-labs/checklist/audit.sh sec-pass" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Automated security audit checklist script verified."

