#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' hrd-host-ns 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'hrd-host-ns' is not running."
  exit 1
fi

PIDM=$(docker inspect --format '{{.HostConfig.PidMode}}' hrd-host-ns)
IPCM=$(docker inspect --format '{{.HostConfig.IpcMode}}' hrd-host-ns)
if [ "$PIDM" = "host" ] || [ "$IPCM" = "host" ]; then
  echo "FAIL: 'hrd-host-ns' still shares host namespaces (PidMode=$PIDM, IpcMode=$IPCM)."
  exit 1
fi

echo "PASS: Container 'hrd-host-ns' isolated from host PID and IPC namespaces."

