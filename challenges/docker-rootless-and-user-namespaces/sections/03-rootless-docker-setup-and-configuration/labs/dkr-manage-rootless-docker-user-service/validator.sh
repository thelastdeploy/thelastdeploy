#!/usr/bin/env bash
set -euo pipefail

UNIT="$HOME/rl-labs/user-svc/.config/systemd/user/docker.service"
URI_FILE="$HOME/rl-labs/user-svc/docker-host.txt"

if ! grep -qx "ExecStart=/usr/bin/dockerd-rootless.sh" "$UNIT" || ! grep -qx "Restart=always" "$UNIT"; then
  echo "FAIL: $UNIT must define ExecStart=/usr/bin/dockerd-rootless.sh and Restart=always."
  exit 1
fi

if [ ! -f "$URI_FILE" ] || [ "$(tr -d '\r\n' < "$URI_FILE")" != "unix:///run/user/1000/docker.sock" ]; then
  echo "FAIL: $URI_FILE must contain 'unix:///run/user/1000/docker.sock'."
  exit 1
fi

echo "PASS: Rootless Docker systemd user unit and DOCKER_HOST URI verified."

