#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' sec-violator 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'sec-violator' is not running."
  exit 1
fi

USR=$(docker inspect --format '{{.Config.User}}' sec-violator)
RO=$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' sec-violator)
DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' sec-violator)
SECOPT=$(docker inspect --format '{{.HostConfig.SecurityOpt}}' sec-violator)
SECCOMP_MODE=$(docker exec sec-violator awk '/^Seccomp:/{print $2}' /proc/self/status | tr -d '\r\n')

if [ "$USR" != "10001:10001" ] || [ "$RO" != "true" ] || [[ "$DROP" != *"ALL"* ]] || [[ "$SECOPT" != *"no-new-privileges"* ]] || [ "$SECCOMP_MODE" != "2" ]; then
  echo "FAIL: 'sec-violator' still has baseline violations (user=$USR, ro=$RO, drop=$DROP, secopt=$SECOPT, seccomp=$SECCOMP_MODE)."
  exit 1
fi

echo "PASS: Security baseline violations remediated on 'sec-violator'."

