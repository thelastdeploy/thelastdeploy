#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-rot-test 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-rot-test' is not running."
  exit 1
fi

LP=$(docker inspect --format '{{.LogPath}}' log-rot-test)
if [ ! -f "${LP}.1" ]; then
  echo "FAIL: Rotated log file ${LP}.1 not found. Write enough output to exceed max-size=10k."
  exit 1
fi

echo "PASS: Container log rotation triggered and verified (${LP}.1 exists)."

