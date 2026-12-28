#!/usr/bin/env bash
set -euo pipefail

if [ "$(docker inspect --format '{{.State.Running}}' log-syslog-app 2>/dev/null || true)" != "true" ]; then
  echo "FAIL: Container 'log-syslog-app' is not running."
  exit 1
fi

DRV=$(docker inspect --format '{{.HostConfig.LogConfig.Type}}' log-syslog-app)
ADDR=$(docker inspect --format '{{index .HostConfig.LogConfig.Config "syslog-address"}}' log-syslog-app)
if [ "$DRV" != "syslog" ] || [ "$ADDR" != "udp://127.0.0.1:5514" ]; then
  echo "FAIL: Expected syslog driver with syslog-address=udp://127.0.0.1:5514, got $DRV / $ADDR."
  exit 1
fi

if [ ! -f /tmp/syslog_rx.log ] || ! grep -q "syslog-test-msg" /tmp/syslog_rx.log; then
  echo "FAIL: Local syslog receiver /tmp/syslog_rx.log did not receive 'syslog-test-msg'."
  exit 1
fi

echo "PASS: Container logs forwarded via syslog driver to local receiver."

