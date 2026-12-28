#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-lint:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-lint:1.0' not found."
  exit 1
fi

STATUS=$(docker run --rm msb-lint:1.0 cat /etc/lint-status 2>/dev/null | tr -d '\r\n' || true)
if [ "$STATUS" != "lint-ok" ]; then
  echo "FAIL: Expected /etc/lint-status to be 'lint-ok', got '$STATUS'."
  exit 1
fi

if docker run --rm msb-lint:1.0 test -e /etc/release-marker 2>/dev/null; then
  echo "FAIL: /etc/release-marker exists; make sure you built with --target lint."
  exit 1
fi

echo "PASS: Specific target stage 'lint' built cleanly as msb-lint:1.0."

