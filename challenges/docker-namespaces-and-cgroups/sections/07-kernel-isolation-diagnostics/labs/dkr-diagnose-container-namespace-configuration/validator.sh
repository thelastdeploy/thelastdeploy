#!/bin/bash
set -euo pipefail

REPORT="$HOME/nc-labs/diag-ns/report.txt"
if [[ ! -f "$REPORT" ]]; then
  echo "FAIL: $REPORT does not exist."
  exit 1
fi

PID=$(docker inspect -f '{{.State.Pid}}' nc-diag-ns-target 2>/dev/null || true)
if [[ -z "$PID" || "$PID" == "0" ]]; then
  echo "FAIL: Container nc-diag-ns-target is not running."
  exit 1
fi

NET_MODE=$(docker inspect -f '{{.HostConfig.NetworkMode}}' nc-diag-ns-target)
C_NET=$(readlink "/proc/$PID/ns/net")
H_NET=$(readlink /proc/1/ns/net)
EXPECTED_NET_ISO="yes"
if [[ "$C_NET" == "$H_NET" ]]; then
  EXPECTED_NET_ISO="no"
fi

C_PID_NS=$(readlink "/proc/$PID/ns/pid")
H_PID_NS=$(readlink /proc/1/ns/pid)
EXPECTED_PID_ISO="yes"
if [[ "$C_PID_NS" == "$H_PID_NS" ]]; then
  EXPECTED_PID_ISO="no"
fi

grep -q "^HOST_PID=$PID$" "$REPORT" || { echo "FAIL: HOST_PID mismatch (expected $PID)"; exit 1; }
grep -q "^NETWORK_MODE=$NET_MODE$" "$REPORT" || { echo "FAIL: NETWORK_MODE mismatch (expected $NET_MODE)"; exit 1; }
grep -q "^NET_ISOLATED=$EXPECTED_NET_ISO$" "$REPORT" || { echo "FAIL: NET_ISOLATED mismatch (expected $EXPECTED_NET_ISO)"; exit 1; }
grep -q "^PID_ISOLATED=$EXPECTED_PID_ISO$" "$REPORT" || { echo "FAIL: PID_ISOLATED mismatch (expected $EXPECTED_PID_ISO)"; exit 1; }

echo "PASS: Namespace configuration diagnosed accurately."

