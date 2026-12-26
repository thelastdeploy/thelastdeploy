#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-verify-overlay-encryption-configuration"

student_exec --step-name "Audit overlay networks for encrypted option" \
  --cmd 'PLAIN_ENC="false"; docker network inspect -f "{{json .Options}}" on-audit-plain | grep -q "\"encrypted\"" && PLAIN_ENC="true"
ENC_ENC="false"; docker network inspect -f "{{json .Options}}" on-audit-enc | grep -q "\"encrypted\"" && ENC_ENC="true"
cat << EOF > "$HOME/on-labs/enc-audit/audit.txt"
ON_AUDIT_PLAIN_ENCRYPTED=$PLAIN_ENC
ON_AUDIT_ENC_ENCRYPTED=$ENC_ENC
REQUIRED_IP_PROTOCOL=50
EOF
cat "$HOME/on-labs/enc-audit/audit.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ON_AUDIT_ENC_ENCRYPTED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Overlay encryption configuration audited."

