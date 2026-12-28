#!/usr/bin/env bash
set -euo pipefail

DASH="$HOME/obs-labs/dashboard/dashboards/container-overview.json"
if [ ! -f "$DASH" ]; then
  echo "FAIL: $DASH does not exist."
  exit 1
fi

if ! curl -fsS "http://localhost:3001/api/search?query=Container" 2>/dev/null | grep -q "container-overview"; then
  echo "FAIL: Grafana did not load dashboard 'container-overview'."
  exit 1
fi

echo "PASS: Provisioned Grafana dashboard loaded and verified."

