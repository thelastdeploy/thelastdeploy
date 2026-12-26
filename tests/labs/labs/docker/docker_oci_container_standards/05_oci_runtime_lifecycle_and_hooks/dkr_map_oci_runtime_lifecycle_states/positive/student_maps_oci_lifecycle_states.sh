#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-map-oci-runtime-lifecycle-states"

student_exec --step-name "Create OCI runtime lifecycle state mappings JSON" \
  --cmd 'cat << "EOF" > "$HOME/oci-labs/lifecycle-map/states.json"
{
  "create": "created",
  "start": "running",
  "kill": "stopped",
  "delete": "deleted"
}
EOF
jq . "$HOME/oci-labs/lifecycle-map/states.json"' \
  --expect-exit-code 0 \
  --expect-stdout-contains '"create": "created"'

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI runtime lifecycle states mapped."

