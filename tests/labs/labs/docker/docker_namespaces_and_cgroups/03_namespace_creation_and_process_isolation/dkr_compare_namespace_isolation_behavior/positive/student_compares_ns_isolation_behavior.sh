#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-namespace-isolation-behavior"

student_exec --step-name "Compare isolated UTS vs --uts=host container hostnames" \
  --cmd 'ISO=$(docker run --rm --hostname isolated-uts alpine:3.18.5 hostname) && HST=$(docker run --rm --uts=host alpine:3.18.5 hostname) && printf "isolated=%s\nhost_shared=%s\n" "$ISO" "$HST" > "$HOME/nc-labs/uts-cmp/uts-compare.txt" && cat "$HOME/nc-labs/uts-cmp/uts-compare.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "isolated=isolated-uts"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Isolated vs. host-shared UTS namespace behavior compared."

