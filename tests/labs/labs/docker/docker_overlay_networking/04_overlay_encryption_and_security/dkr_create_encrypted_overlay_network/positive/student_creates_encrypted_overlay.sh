#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-encrypted-overlay-network"

student_exec --step-name "Create encrypted overlay network and verify option" \
  --cmd 'docker network create --driver overlay --opt encrypted on-secure-net && docker network inspect -f "{{json .Options}}" on-secure-net | grep -q "\"encrypted\"" && printf "NETWORK=on-secure-net\nENCRYPTED=true\n" > "$HOME/on-labs/enc-create/status.txt" && cat "$HOME/on-labs/enc-create/status.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ENCRYPTED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Encrypted overlay network created."

