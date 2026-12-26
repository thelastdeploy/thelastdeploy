#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-audit-swarm-secrets-handling"

student_exec --step-name "Migrate plaintext env secret to Swarm secret" \
  --cmd 'printf "plaintext-123" | docker secret create swops_api_key - && docker service update --detach=true --env-rm API_KEY --secret-add swops_api_key swops-insecure-svc && printf "SECRET_ATTACHED=swops_api_key\nENV_REMOVED=true\n" > "$HOME/swops-labs/audit-secrets/audit.txt" && cat "$HOME/swops-labs/audit-secrets/audit.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "ENV_REMOVED=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm secrets handling audited and remediated."

