#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-consume-secrets-in-swarm-services"

student_exec --step-name "Deploy service with secret and read /run/secrets/sw_api_token" \
  --cmd 'docker service create --detach=true --name sw-secret-app --secret sw_api_token alpine:3.19 sleep 3600
CID=""
for _ in $(seq 1 15); do
  CID=$(docker ps -qf name=sw-secret-app | head -n1 || true)
  [ -n "$CID" ] && break
  sleep 1
done
VAL=$(docker exec "$CID" cat /run/secrets/sw_api_token)
printf "SECRET_PATH=/run/secrets/sw_api_token\nSECRET_VALUE=%s\n" "$VAL" > "$HOME/sw-labs/secrets-use/output.txt"
cat "$HOME/sw-labs/secrets-use/output.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "SECRET_VALUE=tok-9911"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm secret consumed in service."

