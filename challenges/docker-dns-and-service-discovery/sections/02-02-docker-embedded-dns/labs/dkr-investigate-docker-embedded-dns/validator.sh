#!/bin/bash
# validator.sh — docker-dns-and-service-discovery / 02-docker-embedded-dns / dkr-investigate-docker-embedded-dns
set -euo pipefail

FILE="$HOME/dns-labs/embedded_dns.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

NS=$(grep -E '^nameserver=' "$FILE" | head -n1 | cut -d'=' -f2- | tr -d '\r' | xargs || true)
if [ "$NS" != "127.0.0.11" ]; then
  echo "FAIL: Expected nameserver=127.0.0.11 in $FILE, got '${NS:-<missing>}'."
  exit 1
fi

echo "PASS: Embedded DNS nameserver 127.0.0.11 identified."
exit 0

