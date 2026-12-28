#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 05-port-publishing-troubleshooting / dkr-investigate-host-port-conflicts
set -euo pipefail

for c in port-conflict-holder port-app-2; do
  if ! docker inspect "$c" >/dev/null 2>&1 || [ "$(docker inspect "$c" --format '{{.State.Running}}')" != "true" ]; then
    echo "FAIL: Container '$c' must exist and be running."
    exit 1
  fi
done

if ! curl -sf http://localhost:8087 >/dev/null; then
  echo "FAIL: http://localhost:8087 (port-conflict-holder) is not responding."
  exit 1
fi

if ! curl -sf http://localhost:8089 >/dev/null; then
  echo "FAIL: http://localhost:8089 (port-app-2) is not responding."
  exit 1
fi

echo "PASS: Host port conflict resolved by assigning port 8089 to port-app-2."
exit 0

