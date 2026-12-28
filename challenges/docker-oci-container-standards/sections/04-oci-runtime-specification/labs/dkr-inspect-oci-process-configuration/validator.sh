#!/usr/bin/env bash
set -euo pipefail

CFG="$HOME/oci-labs/proc-cfg/config.json"
if ! jq -e '.process.user.uid==10001 and .process.user.gid==10001 and .process.noNewPrivileges==true and .process.args==["/bin/sh","-c","id"]' "$CFG" >/dev/null 2>&1; then
  echo "FAIL: $CFG does not match required process.user, noNewPrivileges, and args values."
  exit 1
fi

echo "PASS: OCI process configuration updated."

