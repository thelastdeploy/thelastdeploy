#!/usr/bin/env bash
set -euo pipefail

POL="$HOME/sc-labs/policy-def/policy.json"
if [ ! -f "$POL" ] || ! jq -e '.max_critical==0 and .require_non_root==true and (.allowed_registries | index("localhost:5000") != null)' "$POL" >/dev/null 2>&1; then
  echo "FAIL: $POL does not match required policy fields."
  exit 1
fi

echo "PASS: Container image security policy defined."

