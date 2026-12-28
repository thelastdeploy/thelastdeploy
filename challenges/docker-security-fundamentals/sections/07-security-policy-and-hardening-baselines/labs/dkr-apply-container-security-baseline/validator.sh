#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-baseline-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-baseline-app' is not running."
  exit 1
fi

USR=$(docker inspect --format '{{.Config.User}}' sec-baseline-app)
RO=$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' sec-baseline-app)
DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' sec-baseline-app)
SECOPT=$(docker inspect --format '{{.HostConfig.SecurityOpt}}' sec-baseline-app)
PIDS=$(docker inspect --format '{{.HostConfig.PidsLimit}}' sec-baseline-app)

if [ "$USR" != "10001:10001" ] || [ "$RO" != "true" ] || [[ "$DROP" != *"ALL"* ]] || [[ "$SECOPT" != *"no-new-privileges"* ]] || [ "$PIDS" -ne 64 ]; then
  echo "FAIL: 'sec-baseline-app' does not meet all baseline controls (user=$USR, ro=$RO, drop=$DROP, secopt=$SECOPT, pids=$PIDS)."
  exit 1
fi

echo "PASS: Container security baseline applied cleanly to 'sec-baseline-app'."

