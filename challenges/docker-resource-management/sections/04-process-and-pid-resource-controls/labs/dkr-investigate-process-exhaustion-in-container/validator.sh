#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/res-labs/pid-exhaust/fork-error.log"
if [ ! -f "$LOG" ]; then
  echo "FAIL: $LOG does not exist."
  exit 1
fi

if ! grep -qiE "can't fork|resource temporarily unavailable|fork:" "$LOG"; then
  echo "FAIL: $LOG does not show a fork limit error from --pids-limit=8."
  exit 1
fi

echo "PASS: Bounded process exhaustion observed and contained by --pids-limit."

