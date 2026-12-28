#!/bin/bash
# validator.sh — docker-compose-dependencies-and-healthchecks / 05-restart-and-failure-behavior / dkr-configure-compose-restart-policy
set -euo pipefail

CID=$(docker compose -p cdh-restart ps -q worker 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'worker' in 'cdh-restart' is not running."
  exit 1
fi

RST=$(docker inspect "$CID" --format '{{.HostConfig.RestartPolicy.Name}}')
if [ "$RST" != "unless-stopped" ]; then
  echo "FAIL: Expected RestartPolicy 'unless-stopped', got '$RST'."
  exit 1
fi

echo "PASS: Compose restart policy 'unless-stopped' verified."
exit 0

