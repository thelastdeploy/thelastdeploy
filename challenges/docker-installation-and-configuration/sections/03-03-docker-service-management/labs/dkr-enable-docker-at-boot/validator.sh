#!/bin/bash
# validator.sh — docker-installation-and-configuration / 03-docker-service-management / dkr-enable-docker-at-boot
set -euo pipefail

ENABLED=$(systemctl is-enabled docker.service || true)
if [ "$ENABLED" != "enabled" ]; then
  echo "FAIL: docker.service is '$ENABLED', expected 'enabled'."
  exit 1
fi

echo "PASS: docker.service is enabled at boot."
exit 0

