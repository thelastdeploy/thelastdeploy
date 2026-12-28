#!/usr/bin/env bash
set -euo pipefail

if ! docker image inspect msb-tester:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'msb-tester:1.0' not found."
  exit 1
fi

RES=$(docker run --rm msb-tester:1.0 cat /etc/test-result 2>/dev/null | tr -d '\r\n' || true)
if [ "$RES" != "tests-passed" ]; then
  echo "FAIL: Expected /etc/test-result to contain 'tests-passed', got '$RES'."
  exit 1
fi

if docker run --rm msb-tester:1.0 test -e /etc/prod-marker 2>/dev/null; then
  echo "FAIL: /etc/prod-marker exists; did you forget --target tester?"
  exit 1
fi

echo "PASS: Targeted stage 'tester' built as msb-tester:1.0."

