#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/configs/verified.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

docker config inspect sw_app_cfg >/dev/null 2>&1 || { echo "FAIL: Config sw_app_cfg not found."; exit 1; }
docker service inspect -f '{{json .Spec.TaskTemplate.ContainerSpec.Configs}}' sw-cfg-app 2>/dev/null | grep -q "/etc/app/app.conf" || {
  echo "FAIL: sw-cfg-app does not mount sw_app_cfg at /etc/app/app.conf."
  exit 1
}

grep -q "^CONFIG_NAME=sw_app_cfg$" "$OUT" || { echo "FAIL: CONFIG_NAME=sw_app_cfg missing"; exit 1; }
grep -q "^TARGET_PATH=/etc/app/app.conf$" "$OUT" || { echo "FAIL: TARGET_PATH=/etc/app/app.conf missing"; exit 1; }

echo "PASS: Swarm config deployed and mounted."

