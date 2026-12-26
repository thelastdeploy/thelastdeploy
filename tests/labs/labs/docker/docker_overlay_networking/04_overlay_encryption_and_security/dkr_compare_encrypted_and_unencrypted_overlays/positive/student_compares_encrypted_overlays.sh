#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-encrypted-and-unencrypted-overlays"

student_exec --step-name "Compare MTU and options between plain and encrypted overlays" \
  --cmd 'P_MTU=$(docker exec on-cmp-plain-ctr cat /sys/class/net/eth0/mtu)
E_MTU=$(docker exec on-cmp-enc-ctr cat /sys/class/net/eth0/mtu)
docker network inspect -f "{{json .Options}}" on-cmp-enc | grep -q "\"encrypted\""
cat << EOF > "$HOME/on-labs/enc-compare/compare.txt"
PLAIN_MTU=$P_MTU
ENC_MTU=$E_MTU
ENC_OPTION_PRESENT=true
EOF
cat "$HOME/on-labs/enc-compare/compare.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ENC_OPTION_PRESENT=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Encrypted and unencrypted overlay comparison verified."

