#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-explore-containerd-client-commands"

student_exec --step-name "List containerd namespaces with ctr" \
  --cmd 'ctr namespaces ls -q > "$HOME/cr-labs/ctr-cmds/namespaces.txt" && cat "$HOME/cr-labs/ctr-cmds/namespaces.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "moby"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd namespaces listed with ctr."

