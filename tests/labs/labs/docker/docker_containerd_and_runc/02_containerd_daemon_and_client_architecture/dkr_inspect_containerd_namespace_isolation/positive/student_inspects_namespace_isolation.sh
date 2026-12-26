#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-namespace-isolation"

student_exec --step-name "Verify cr-ns-demo isolation between moby and default namespaces" \
  --cmd 'CID=$(docker inspect --format "{{.Id}}" cr-ns-demo) && ctr -n moby containers ls -q | grep -q "$CID" && ! ctr -n default containers ls -q | grep -q "$CID" && printf "moby=present\ndefault=absent\n" > "$HOME/cr-labs/ns-iso/isolation.txt" && cat "$HOME/cr-labs/ns-iso/isolation.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "moby=present"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd namespace isolation verified."

