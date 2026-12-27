#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-and-manage-swarm-secrets"

student_exec --step-name "Create Swarm secret and verify metadata does not expose value" \
  --cmd 'printf "s3cr3t-value" | docker secret create sw_db_pass - && ! docker secret inspect sw_db_pass | grep -q "s3cr3t-value" && printf "SECRET_NAME=sw_db_pass\nVALUE_EXPOSED_IN_INSPECT=false\n" > "$HOME/sw-labs/secrets-create/secret.txt" && cat "$HOME/sw-labs/secrets-create/secret.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "VALUE_EXPOSED_IN_INSPECT=false"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm secret created and inspected."

