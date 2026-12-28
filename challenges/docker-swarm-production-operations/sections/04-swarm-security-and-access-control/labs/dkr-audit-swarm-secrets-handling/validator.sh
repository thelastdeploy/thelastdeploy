#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/audit-secrets/audit.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

ENV_STR=$(docker service inspect -f '{{.Spec.TaskTemplate.ContainerSpec.Env}}' swops-insecure-svc 2>/dev/null || true)
SEC_STR=$(docker service inspect -f '{{json .Spec.TaskTemplate.ContainerSpec.Secrets}}' swops-insecure-svc 2>/dev/null || true)

if echo "$ENV_STR" | grep -q "API_KEY="; then
  echo "FAIL: Plaintext API_KEY is still in swops-insecure-svc Env."
  exit 1
fi
echo "$SEC_STR" | grep -q "swops_api_key" || { echo "FAIL: swops_api_key secret not attached."; exit 1; }

grep -q "^SECRET_ATTACHED=swops_api_key$" "$OUT" || { echo "FAIL: SECRET_ATTACHED=swops_api_key missing"; exit 1; }
grep -q "^ENV_REMOVED=true$" "$OUT" || { echo "FAIL: ENV_REMOVED=true missing"; exit 1; }

echo "PASS: Swarm secrets handling audited and remediated."

