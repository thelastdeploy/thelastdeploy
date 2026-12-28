#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 05-dns-configuration-and-upstream-resolution / dkr-configure-container-dns-search-domains
set -euo pipefail

if ! docker inspect dns-search-box >/dev/null 2>&1 || [ "$(docker inspect dns-search-box --format '{{.State.Running}}')" != "true" ]; then
  echo "FAIL: Container 'dns-search-box' must exist and be running."
  exit 1
fi

SEARCH_JSON=$(docker inspect dns-search-box --format '{{json .HostConfig.DnsSearch}}')
if ! echo "$SEARCH_JSON" | jq -e 'index("prod.internal") != null and index("svc.local") != null' >/dev/null 2>&1; then
  echo "FAIL: Expected HostConfig.DnsSearch to contain prod.internal and svc.local, got: $SEARCH_JSON"
  exit 1
fi

echo "PASS: Container DNS search domains configured."
exit 0

