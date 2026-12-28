#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 03-container-names-and-network-aliases / dkr-resolve-containers-by-name
set -euo pipefail

if ! docker network inspect dns-app-net >/dev/null 2>&1; then
  echo "FAIL: Network 'dns-app-net' does not exist."
  exit 1
fi

for c in dns-redis dns-worker; do
  if ! docker inspect "$c" >/dev/null 2>&1 || [ "$(docker inspect "$c" --format '{{.State.Running}}')" != "true" ]; then
    echo "FAIL: Container '$c' must exist and be running."
    exit 1
  fi
done

if ! docker exec dns-worker nc -zv -w 2 dns-redis 6379 >/dev/null 2>&1; then
  echo "FAIL: 'dns-worker' cannot resolve or connect to 'dns-redis:6379'."
  exit 1
fi

echo "PASS: Container name resolution verified."
exit 0

