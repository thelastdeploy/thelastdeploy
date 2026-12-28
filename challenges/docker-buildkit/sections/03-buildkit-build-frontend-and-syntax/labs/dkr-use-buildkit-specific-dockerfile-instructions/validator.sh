#!/usr/bin/env bash
set -euo pipefail

DF="$HOME/bk-labs/bk-instr/Dockerfile"
if ! grep -q -- "--chmod=0755" "$DF"; then
  echo "FAIL: $DF must use COPY --chmod=0755."
  exit 1
fi

if ! grep -q "RUN <<EOF" "$DF"; then
  echo "FAIL: $DF must use a RUN <<EOF heredoc block."
  exit 1
fi

if ! docker image inspect bk-instr:1.0 >/dev/null 2>&1; then
  echo "FAIL: Image 'bk-instr:1.0' not found."
  exit 1
fi

OUT=$(docker run --rm bk-instr:1.0 /usr/local/bin/run.sh 2>/dev/null | tr -d '\r\n' || true)
if [ "$OUT" != "script-ok" ]; then
  echo "FAIL: Executing /usr/local/bin/run.sh in bk-instr:1.0 returned '$OUT', expected 'script-ok'."
  exit 1
fi

HD=$(docker run --rm bk-instr:1.0 cat /etc/heredoc.txt 2>/dev/null | tr -d '\r\n' || true)
if [ "$HD" != "heredoc-ok" ]; then
  echo "FAIL: Expected /etc/heredoc.txt to contain 'heredoc-ok', got '$HD'."
  exit 1
fi

echo "PASS: BuildKit COPY --chmod and RUN heredoc instructions verified."

