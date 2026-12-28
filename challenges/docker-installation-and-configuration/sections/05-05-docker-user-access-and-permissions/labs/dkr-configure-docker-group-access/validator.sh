#!/bin/bash
# validator.sh — docker-installation-and-configuration / 05-docker-user-access-and-permissions / dkr-configure-docker-group-access
set -euo pipefail

if ! id -u devops >/dev/null 2>&1; then
  echo "FAIL: User 'devops' does not exist."
  exit 1
fi

if ! id -nG devops | tr ' ' '\n' | grep -qx 'docker'; then
  echo "FAIL: User 'devops' is not in the 'docker' group."
  exit 1
fi

echo "PASS: User 'devops' added to the 'docker' group."
exit 0

