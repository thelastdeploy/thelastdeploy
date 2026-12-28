#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/ssh-forward/Dockerfile"
if ! grep -q "type=ssh" "$DF"; then
  echo "FAIL: $DF must use RUN --mount=type=ssh."
  exit 1
fi

if ! docker image inspect bk-ssh:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-ssh:1.0' not found."
  exit 1
fi

STATUS=$(docker run --rm bk-ssh:1.0 cat /etc/ssh-status 2>/dev/null | tr -d '\r\n' || true)
if [ "$STATUS" != "ssh-forwarded" ]; then
  echo "FAIL: Expected /etc/ssh-status to contain 'ssh-forwarded', got '$STATUS'."
  exit 1
fi

echo "PASS: SSH agent socket forwarded into BuildKit build cleanly."

