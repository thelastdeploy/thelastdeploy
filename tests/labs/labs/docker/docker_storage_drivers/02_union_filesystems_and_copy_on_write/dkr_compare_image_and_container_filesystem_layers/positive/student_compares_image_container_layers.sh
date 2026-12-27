#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-image-and-container-filesystem-layers"

student_exec --step-name "Create runtime file and compare image vs container layers" \
  --cmd 'LAYERS=$(docker image inspect -f "{{len .RootFS.Layers}}" alpine:3.19) && docker exec sd-cmp-ctr touch /tmp/runtime-only.txt && docker diff sd-cmp-ctr | grep -q "/tmp/runtime-only.txt" && printf "IMAGE_LAYERS=%s\nCONTAINER_DIFF_PRESENT=true\n" "$LAYERS" > "$HOME/sd-labs/cmp-layers/summary.txt" && cat "$HOME/sd-labs/cmp-layers/summary.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CONTAINER_DIFF_PRESENT=true"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Image and container filesystem layers compared."

