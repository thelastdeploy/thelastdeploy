#!/bin/bash
# validator.sh — docker-installation-and-configuration / 06-docker-installation-troubleshooting / dkr-recover-docker-daemon-startup
set -euo pipefail

if [ -f /etc/docker/daemon.json ]; then
  if ! dockerd --validate --config-file /etc/docker/daemon.json >/dev/null 2>&1; then
    echo "FAIL: /etc/docker/daemon.json still fails 'dockerd --validate'."
    exit 1
  fi
fi

STATE=$(systemctl is-active docker.service || true)
if [ "$STATE" != "active" ]; then
  echo "FAIL: docker.service is '$STATE', expected 'active'."
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "FAIL: 'docker info' failed."
  exit 1
fi

echo "PASS: Docker daemon startup recovered."
exit 0

