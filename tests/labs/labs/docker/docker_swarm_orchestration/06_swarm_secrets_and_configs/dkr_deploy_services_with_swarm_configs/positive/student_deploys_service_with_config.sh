#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-deploy-services-with-swarm-configs"

student_exec --step-name "Create Swarm config and deploy service mounting it" \
  --cmd 'docker config create sw_app_cfg "$HOME/sw-labs/configs/app.conf"
docker service create --detach=true --name sw-cfg-app --config source=sw_app_cfg,target=/etc/app/app.conf alpine:3.19 sleep 3600
CID=""
for _ in $(seq 1 15); do
  CID=$(docker ps -qf name=sw-cfg-app | head -n1 || true)
  [ -n "$CID" ] && break
  sleep 1
done
docker exec "$CID" grep -q "mode=production" /etc/app/app.conf
printf "CONFIG_NAME=sw_app_cfg\nTARGET_PATH=/etc/app/app.conf\n" > "$HOME/sw-labs/configs/verified.txt"
cat "$HOME/sw-labs/configs/verified.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "TARGET_PATH=/etc/app/app.conf"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm config deployed and mounted."

