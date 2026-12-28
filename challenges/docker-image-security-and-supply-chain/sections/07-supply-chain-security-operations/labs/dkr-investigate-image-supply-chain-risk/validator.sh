#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/sc-labs/risk-audit/Dockerfile"
if grep -q ":latest" "$DF"; then
  echo "FAIL: $DF still uses a mutable ':latest' tag."
  exit 1
fi

if ! docker image inspect sc-remediated:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'sc-remediated:1.0' not found."
  exit 1
fi

USR=$(docker image inspect --format '{{.Config.User}}' sc-remediated:1.0)
if [ "$USR" != "10001:10001" ]; then
  echo "FAIL: Expected Config.User=10001:10001 on sc-remediated:1.0, got '$USR'."
  exit 1
fi

echo "PASS: Supply-chain risks remediated in Dockerfile and image."

