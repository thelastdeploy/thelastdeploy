#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-examine-overlayfs-layer-directories"

student_exec --step-name "Save GraphDriver.Data JSON and root mount line" \
  --cmd 'docker inspect -f "{{if .GraphDriver}}{{json .GraphDriver.Data}}{{else}}null{{end}}" sd-ofs-dirs-ctr > "$HOME/sd-labs/ofs-dirs/graph-data.json" && docker exec sd-ofs-dirs-ctr grep " / " /proc/mounts > "$HOME/sd-labs/ofs-dirs/mount.txt" && cat "$HOME/sd-labs/ofs-dirs/mount.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains " / "

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OverlayFS layer directories and mount metadata examined."

