#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 05-dns-configuration-and-upstream-resolution / dkr-configure-container-dns-server
set -euo pipefail

if ! docker inspect dns-custom-resolver >/dev/null 2>&1 || [ "$(docker inspect dns-custom-resolver --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'dns-custom-resolver' must exist and be running."
  exit 1
fi

DNS_JSON=$(docker inspect dns-custom-resolver --format '{{json .HostConfig.Dns}}')
if ! echo "$DNS_JSON" | jq -e 'index("1.1.1.1") != null and index("8.8.8.8") != null' >/dev/null 2>&1; then
  echo "FAIL: Expected HostConfig.Dns to contain 1.1.1.1 and 8.8.8.8, got: $DNS_JSON"
  exit 1
fi

echo "PASS: Custom DNS servers configured on container."
exit 0

