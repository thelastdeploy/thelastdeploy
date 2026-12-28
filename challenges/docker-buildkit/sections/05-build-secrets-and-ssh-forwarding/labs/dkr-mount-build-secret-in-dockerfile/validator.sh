#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/mount-secret/Dockerfile"
if ! grep -q "type=secret" "$DF" || ! grep -q "target=/tmp/npm_auth" "$DF"; then
  echo "FAIL: $DF must mount secret id=npm_auth at target=/tmp/npm_auth."
  exit 1
fi

if ! docker image inspect bk-secret-mount:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-secret-mount:1.0' not found."
  exit 1
fi

LEN=$(docker run --rm bk-secret-mount:1.0 cat /etc/secret-len 2>/dev/null | tr -d ' \r\n' || true)
if [ "$LEN" != "14" ]; then
  echo "FAIL: Expected /etc/secret-len to be '14', got '$LEN'."
  exit 1
fi

if docker run --rm bk-secret-mount:1.0 test -e /tmp/npm_auth 2>/dev/null; then
  echo "FAIL: /tmp/npm_auth should not exist in the final image."
  exit 1
fi

echo "PASS: BuildKit secret mounted at custom target and consumed safely."

