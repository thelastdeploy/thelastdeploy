#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/hrd-labs/harden-compose"
cd "$DIR"

CID=$(docker compose ps -q app 2>/dev/null || true)
if [ -z "$CID" ]; then
  echo "FAIL: Service 'app' is not running."
  exit 1
fi

USR=$(docker inspect --format '{{.Config.User}}' "$CID")
PRIV=$(docker inspect --format '{{.HostConfig.Privileged}}' "$CID")
RO=$(docker inspect --format '{{.HostConfig.ReadonlyRootfs}}' "$CID")
DROP=$(docker inspect --format '{{.HostConfig.CapDrop}}' "$CID")
SECOPT=$(docker inspect --format '{{.HostConfig.SecurityOpt}}' "$CID")
PIDS=$(docker inspect --format '{{.HostConfig.PidsLimit}}' "$CID")

if [ "$USR" != "10001:10001" ] || [ "$PRIV" = "true" ] || [ "$RO" != "true" ] || [[ "$DROP" != *"ALL"* ]] || [[ "$SECOPT" != *"no-new-privileges"* ]] || [ "$PIDS" -ne 64 ]; then
  echo "FAIL: Service 'app' is not fully hardened (user=$USR, priv=$PRIV, ro=$RO, drop=$DROP, secopt=$SECOPT, pids=$PIDS)."
  exit 1
fi

echo "PASS: Existing Compose deployment hardened and verified."

