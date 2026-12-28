#!/bin/bash
# validator.sh — docker-installation-and-configuration / 03-docker-service-management / dkr-investigate-docker-service-failures
set -euo pipefail

if [ -f /etc/docker/daemon.json ]; then
  if ! jq empty /etc/docker/daemon.json >/dev/null 2>&1; then
    echo "FAIL: /etc/docker/daemon.json still contains invalid JSON."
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

echo "PASS: Docker service failure diagnosed and recovered."
exit 0

