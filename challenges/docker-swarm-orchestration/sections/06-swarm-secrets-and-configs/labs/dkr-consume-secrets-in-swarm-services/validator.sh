#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/secrets-use/output.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

docker service inspect -f '{{json .Spec.TaskTemplate.ContainerSpec.Secrets}}' sw-secret-app 2>/dev/null | grep -q "sw_api_token" || {
  echo "FAIL: sw-secret-app does not have sw_api_token attached."
  exit 1
}

grep -q "^SECRET_PATH=/run/secrets/sw_api_token$" "$OUT" || { echo "FAIL: SECRET_PATH=/run/secrets/sw_api_token missing"; exit 1; }
grep -q "^SECRET_VALUE=tok-9911$" "$OUT" || { echo "FAIL: SECRET_VALUE=tok-9911 missing"; exit 1; }

echo "PASS: Swarm secret consumed in service."

