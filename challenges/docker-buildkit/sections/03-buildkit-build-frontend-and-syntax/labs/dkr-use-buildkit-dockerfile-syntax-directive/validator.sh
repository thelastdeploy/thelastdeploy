#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/syntax-dir/Dockerfile"
if [ ! -f "$DF" ]; then
  echo "FAIL: $DF not found."
  exit 1
fi

FIRST_LINE=$(head -n 1 "$DF" | tr -d '\r')
if [[ "$FIRST_LINE" != "# syntax=docker/dockerfile:1"* ]]; then
  echo "FAIL: Line 1 of $DF must start with '# syntax=docker/dockerfile:1'."
  exit 1
fi

if ! docker image inspect bk-syntax:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-syntax:1.0' not found."
  exit 1
fi

CONF=$(docker run --rm bk-syntax:1.0 cat /etc/service.conf 2>/dev/null | tr -d '\r\n' || true)
if [ "$CONF" != "mode=buildkit" ]; then
  echo "FAIL: Expected /etc/service.conf inside bk-syntax:1.0 to contain 'mode=buildkit', got '$CONF'."
  exit 1
fi

echo "PASS: Dockerfile uses # syntax=docker/dockerfile:1 and built bk-syntax:1.0."

