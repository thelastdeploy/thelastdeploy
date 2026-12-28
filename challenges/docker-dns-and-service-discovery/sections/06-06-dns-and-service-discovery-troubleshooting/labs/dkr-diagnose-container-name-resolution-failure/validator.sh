#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 06-dns-and-service-discovery-troubleshooting / dkr-diagnose-container-name-resolution-failure
set -euo pipefail

if ! docker network inspect dns-fixed-net >/dev/null 2>&1; then
  echo "FAIL: Network 'dns-fixed-net' does not exist."
  exit 1
fi

for c in dns-broken-1 dns-broken-2; do
  if ! docker inspect "$c" --format '{{json .NetworkSettings.Networks}}' | jq -e 'has("dns-fixed-net")' >/dev/null 2>&1; then
    echo "FAIL: Container '$c' is not connected to 'dns-fixed-net'."
    exit 1
  fi
done

if ! docker exec dns-broken-2 wget -qO- http://dns-broken-1 >/dev/null 2>&1; then
  echo "FAIL: 'dns-broken-2' cannot reach 'http://dns-broken-1'."
  exit 1
fi

echo "PASS: Container name resolution restored via user-defined network."
exit 0

