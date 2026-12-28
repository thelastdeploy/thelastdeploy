#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 05-docker-exec-and-command-interaction / dkr-run-interactive-container-sessions
set -euo pipefail

if ! docker inspect cli-interactive-box >/dev/null 2>&1; then
  echo "FAIL: Container 'cli-interactive-box' does not exist."
  exit 1
fi

NOTE=$(docker exec cli-interactive-box cat /opt/session_note.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
WHO=$(docker exec cli-interactive-box cat /opt/whoami.txt 2>/dev/null | tr -d '\r\n' | xargs || true)

if [ "$NOTE" != "interactive-ok" ]; then
  echo "FAIL: Expected /opt/session_note.txt to contain 'interactive-ok', got '${NOTE:-<missing>}'."
  exit 1
fi

if [ "$WHO" != "root" ]; then
  echo "FAIL: Expected /opt/whoami.txt to contain 'root', got '${WHO:-<missing>}'."
  exit 1
fi

echo "PASS: Interactive container session tasks verified."
exit 0

