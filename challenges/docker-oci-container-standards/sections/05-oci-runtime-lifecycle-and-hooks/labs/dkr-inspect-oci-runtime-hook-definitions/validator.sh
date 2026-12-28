#!/usr/bin/env bash
set -euo pipefail

CFG="$HOME/oci-labs/hook-defs/config.json"
if ! jq -e '.hooks.poststart[0] | .path=="/usr/local/bin/notify-ready" and .timeout==5 and (.args | index("--ok") != null)' "$CFG" >/dev/null 2>&1; then
  echo "FAIL: $CFG does not contain the required .hooks.poststart[0] definition."
  exit 1
fi

echo "PASS: OCI runtime poststart hook definition configured."

