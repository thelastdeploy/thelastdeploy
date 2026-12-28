#!/bin/bash
# validator.sh — docker-installation-and-configuration / 02-installing-docker-engine / dkr-install-docker-engine
set -euo pipefail

FILE="$HOME/docker-install/packages.txt"

for pkg in docker-ce docker-ce-cli containerd.io docker-compose-plugin; do
  if ! dpkg -s "$pkg" >/dev/null 2>&1; then
    echo "FAIL: Package '$pkg' is not installed."
    exit 1
  fi
done

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

for pkg in docker-ce docker-ce-cli containerd.io docker-compose-plugin; do
  if ! grep -qE "^${pkg}[[:space:]]+" "$FILE"; then
    echo "FAIL: '$pkg' is missing from $FILE."
    exit 1
  fi
done

echo "PASS: Official Docker Engine packages installed and recorded."
exit 0

