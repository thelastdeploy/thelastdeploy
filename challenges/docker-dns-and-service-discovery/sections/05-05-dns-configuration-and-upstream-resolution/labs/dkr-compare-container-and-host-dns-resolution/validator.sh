#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 05-dns-configuration-and-upstream-resolution / dkr-compare-container-and-host-dns-resolution
set -euo pipefail

FILE="$HOME/dns-labs/dns_upstream.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

RES=$(grep -E '^resolv_nameserver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
UP=$(grep -E '^configured_upstream=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)

if [ "$RES" != "127.0.0.11" ] || [ "$UP" != "9.9.9.9" ]; then
  echo "FAIL: Expected resolv_nameserver=127.0.0.11 and configured_upstream=9.9.9.9 in $FILE."
  exit 1
fi

echo "PASS: Container embedded DNS vs upstream resolver verified."
exit 0

