#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-oci-process-configuration"

student_exec --step-name "Update process configuration in config.json" \
  --cmd 'CFG="$HOME/oci-labs/proc-cfg/config.json" && jq ".process.user.uid=10001 | .process.user.gid=10001 | .process.noNewPrivileges=true | .process.args=[\"/bin/sh\",\"-c\",\"id\"]" "$CFG" > "$CFG.tmp" && mv "$CFG.tmp" "$CFG" && jq ".process | {user, noNewPrivileges, args}" "$CFG"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "10001"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI process configuration updated."

