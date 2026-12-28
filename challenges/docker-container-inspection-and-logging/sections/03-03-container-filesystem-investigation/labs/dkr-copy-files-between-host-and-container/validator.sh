#!/bin/bash
# validator.sh — docker-container-inspection-and-logging / 03-container-filesystem-investigation / dkr-copy-files-between-host-and-container
set -euo pipefail

HOST_RPT="$HOME/insp-labs/report.txt"
if [ ! -f "$HOST_RPT" ] || [ "$(tr -d '\r\n' < "$HOST_RPT" | xargs)" != "container-report" ]; then
  echo "FAIL: Expected $HOST_RPT to contain 'container-report'."
  exit 1
fi

CONT_NOTE=$(docker exec insp-cp-app cat /opt/host_note.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$CONT_NOTE" != "host-note" ]; then
  echo "FAIL: Expected /opt/host_note.txt inside 'insp-cp-app' to contain 'host-note', got '${CONT_NOTE:-<missing>}'."
  exit 1
fi

echo "PASS: Bidirectional docker cp verified."
exit 0

