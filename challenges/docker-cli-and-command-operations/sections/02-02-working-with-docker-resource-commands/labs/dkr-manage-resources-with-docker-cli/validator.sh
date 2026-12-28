#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 02-working-with-docker-resource-commands / dkr-manage-resources-with-docker-cli
set -euo pipefail

if docker inspect cli-manage-old >/dev/null 2>&1; then
  echo "FAIL: Legacy container 'cli-manage-old' still exists."
  exit 1
fi

if ! docker volume inspect cli-app-data >/dev/null 2>&1; then
  echo "FAIL: Volume 'cli-app-data' does not exist."
  exit 1
fi

if ! docker network inspect cli-app-net >/dev/null 2>&1; then
  echo "FAIL: Network 'cli-app-net' does not exist."
  exit 1
fi

if ! docker inspect cli-app-worker >/dev/null 2>&1; then
  echo "FAIL: Container 'cli-app-worker' does not exist."
  exit 1
fi

RUNNING=$(docker inspect cli-app-worker --format '{{.State.Running}}')
if [ "$RUNNING" != "true" ]; then
  echo "FAIL: Container 'cli-app-worker' is not running."
  exit 1
fi

NET_CHECK=$(docker inspect cli-app-worker --format '{{json .NetworkSettings.Networks}}')
if ! echo "$NET_CHECK" | jq -e 'has("cli-app-net")' >/dev/null 2>&1; then
  echo "FAIL: 'cli-app-worker' is not attached to network 'cli-app-net'."
  exit 1
fi

MOUNT_CHECK=$(docker inspect cli-app-worker --format '{{json .Mounts}}')
if ! echo "$MOUNT_CHECK" | jq -e '.[] | select(.Name=="cli-app-data" and .Destination=="/data")' >/dev/null 2>&1; then
  echo "FAIL: Volume 'cli-app-data' is not mounted at '/data' in 'cli-app-worker'."
  exit 1
fi

echo "PASS: Docker resources created, wired, and legacy container removed."
exit 0

