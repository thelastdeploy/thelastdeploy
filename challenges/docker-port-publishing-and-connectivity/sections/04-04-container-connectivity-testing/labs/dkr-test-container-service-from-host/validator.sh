#!/bin/bash
# validator.sh — docker-port-publishing-and-connectivity / 04-container-connectivity-testing / dkr-test-container-service-from-host
set -euo pipefail

FILE="$HOME/port-labs/http_response.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

ACT=$(tr -d '\r\n' < "$FILE" | xargs)
if [ "$ACT" != "hello-port-8082" ]; then
  echo "FAIL: Expected 'hello-port-8082' in $FILE, got '$ACT'."
  exit 1
fi

echo "PASS: Container HTTP service tested from host."
exit 0

