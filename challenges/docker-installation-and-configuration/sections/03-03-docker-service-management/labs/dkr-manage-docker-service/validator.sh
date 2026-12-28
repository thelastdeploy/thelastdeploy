#!/bin/bash
# validator.sh — docker-installation-and-configuration / 03-docker-service-management / dkr-manage-docker-service
set -euo pipefail

STATE=$(systemctl is-active docker.service || true)
if [ "$STATE" != "active" ]; then
  echo "FAIL: docker.service is '$STATE', expected 'active'."
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "FAIL: 'docker info' failed even though service is active."
  exit 1
fi

echo "PASS: docker.service is active and responding."
exit 0

