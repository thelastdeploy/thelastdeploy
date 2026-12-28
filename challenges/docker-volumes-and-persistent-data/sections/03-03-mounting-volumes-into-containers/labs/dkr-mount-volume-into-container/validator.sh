#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 03-mounting-volumes-into-containers / dkr-mount-volume-into-container
set -euo pipefail

if ! docker inspect vol-web-app >/dev/null 2>&1; then
  echo "FAIL: Container 'vol-web-app' does not exist."
  exit 1
fi

if [ "$(docker inspect vol-web-app --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'vol-web-app' is not running."
  exit 1
fi

MOUNTS=$(docker inspect vol-web-app --format '{{json .Mounts}}')
if ! echo "$MOUNTS" | jq -e '.[] | select(.Type=="volume" and .Name=="vol-web-data" and .Destination=="/var/lib/app")' >/dev/null 2>&1; then
  echo "FAIL: Volume 'vol-web-data' is not mounted at '/var/lib/app' in 'vol-web-app'."
  exit 1
fi

echo "PASS: Volume 'vol-web-data' mounted into 'vol-web-app'."
exit 0

