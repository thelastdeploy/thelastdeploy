#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-container-filesystem-layers"

student_exec --step-name "Inspect container GraphDriver name and root filesystem type" \
  --cmd 'DRV=$(docker inspect -f "{{if .GraphDriver}}{{.GraphDriver.Name}}{{end}}" sd-layers-ctr) && { [ -n "$DRV" ] || DRV=$(docker info --format "{{.Driver}}"); } && FS=$(docker exec sd-layers-ctr stat -fc %T /) && printf "DRIVER=%s\nROOT_FSTYPE=%s\n" "$DRV" "$FS" > "$HOME/sd-labs/fs-layers/layers.txt" && cat "$HOME/sd-labs/fs-layers/layers.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "DRIVER="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container filesystem layers inspected."

