#!/usr/bin/env bash
set -euo pipefail

if ! curl -fsS http://localhost:9093/api/v1/rules 2>/dev/null | grep -q "InstanceDown"; then
  echo "FAIL: Prometheus /api/v1/rules does not list 'InstanceDown'."
  exit 1
fi

echo "PASS: Prometheus alerting rule 'InstanceDown' loaded."

