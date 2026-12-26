#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-oci-runtime-hook-definitions"

student_exec --step-name "Add poststart hook definition to config.json" \
  --cmd 'CFG="$HOME/oci-labs/hook-defs/config.json" && jq ".hooks.poststart = [{\"path\": \"/usr/local/bin/notify-ready\", \"args\": [\"notify-ready\", \"--ok\"], \"timeout\": 5}]" "$CFG" > "$CFG.tmp" && mv "$CFG.tmp" "$CFG" && jq ".hooks.poststart" "$CFG"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "/usr/local/bin/notify-ready"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI runtime poststart hook definition configured."

