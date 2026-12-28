#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect bk-secret-pass:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-secret-pass:1.0' not found."
  exit 1
fi

STATUS=$(docker run --rm bk-secret-pass:1.0 cat /etc/token-status 2>/dev/null | tr -d '\r\n' || true)
if [ "$STATUS" != "token-present" ]; then
  echo "FAIL: Expected /etc/token-status to contain 'token-present', got '$STATUS'."
  exit 1
fi

if docker run --rm bk-secret-pass:1.0 test -e /run/secrets/repo_token 2>/dev/null; then
  echo "FAIL: /run/secrets/repo_token leaked into the final image."
  exit 1
fi

echo "PASS: BuildKit secret passed ephemerally without leaking into image layers."

