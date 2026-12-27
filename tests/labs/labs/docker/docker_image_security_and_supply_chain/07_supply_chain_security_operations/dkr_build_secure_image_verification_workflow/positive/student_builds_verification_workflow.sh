#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Secure Image Verification Workflow
# Module: docker-image-security-and-supply-chain
# Section: 07-supply-chain-security-operations
# Lab ID: dkr-build-secure-image-verification-workflow
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-secure-image-verification-workflow"

# Step 1: Create executable verify-image.sh checking Config.User and Cosign signature
student_exec \
  --step-name "Create executable verify-image.sh script" \
  --cmd "cat <<'EOF' > \$HOME/sc-labs/verify-wf/verify-image.sh
#!/usr/bin/env bash
set -euo pipefail
IMG=\"\$1\"
USR=\$(docker image inspect --format '{{.Config.User}}' \"\$IMG\")
[ -n \"\$USR\" ] || exit 1
docker run --rm --network host -v \"\$HOME/sc-labs/verify-wf:/keys\" gcr.io/projectsigstore/cosign:v2.2.4 verify --key /keys/cosign.pub --allow-insecure-registry \"\$IMG\"
EOF
chmod +x \$HOME/sc-labs/verify-wf/verify-image.sh" \
  --expect-exit-code 0

# Step 2: Run verify-image.sh on localhost:5000/sc-wf-app:1.0 and save wf-result.txt
student_exec \
  --step-name "Run verify-image.sh on sc-wf-app:1.0" \
  --cmd "\$HOME/sc-labs/verify-wf/verify-image.sh localhost:5000/sc-wf-app:1.0 > \$HOME/sc-labs/verify-wf/wf-result.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Secure image verification workflow script verified."

