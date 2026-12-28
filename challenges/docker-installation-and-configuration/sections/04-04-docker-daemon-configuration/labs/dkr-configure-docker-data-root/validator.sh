#!/bin/bash
# validator.sh — docker-installation-and-configuration / 04-docker-daemon-configuration / dkr-configure-docker-data-root
set -euo pipefail

if [ ! -d /var/lib/docker-custom ]; then
  echo "FAIL: Directory /var/lib/docker-custom does not exist."
  exit 1
fi

ROOT_DIR=$(docker info --format '{{.DockerRootDir}}')
if [ "$ROOT_DIR" != "/var/lib/docker-custom" ]; then
  echo "FAIL: Expected DockerRootDir='/var/lib/docker-custom', got '$ROOT_DIR'."
  exit 1
fi

echo "PASS: Docker data-root configured to /var/lib/docker-custom."
exit 0

