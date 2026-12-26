#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Enforces Image Source Allowlist
# Module: docker-image-security-and-supply-chain
# Section: 05-secure-image-distribution
# Lab ID: dkr-enforce-image-source-allowlist
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-enforce-image-source-allowlist"

# Step 1: Create executable check-source.sh allowlist script
student_exec \
  --step-name "Create executable check-source.sh script" \
  --cmd "cat <<'EOF' > \$HOME/sc-labs/allowlist/check-source.sh
#!/usr/bin/env bash
set -euo pipefail
case \"\$1\" in
  localhost:5000/*|docker.io/library/*) exit 0 ;;
  *) exit 1 ;;
esac
EOF
chmod +x \$HOME/sc-labs/allowlist/check-source.sh" \
  --expect-exit-code 0

# Step 2: Test allowed image source
student_exec \
  --step-name "Test allowed image source localhost:5000/app:1.0" \
  --cmd "\$HOME/sc-labs/allowlist/check-source.sh localhost:5000/app:1.0" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image source allowlist check verified."

