#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-containerd-shim-processes"

student_exec --step-name "Locate containerd-shim process for cr-shim-ctr" \
  --cmd 'CID=$(docker inspect --format "{{.Id}}" cr-shim-ctr) && ps -ef | grep "[c]ontainerd-shim" | grep "$CID" > "$HOME/cr-labs/shims/shim-proc.txt" && cat "$HOME/cr-labs/shims/shim-proc.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "containerd-shim"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd-shim process examined."

