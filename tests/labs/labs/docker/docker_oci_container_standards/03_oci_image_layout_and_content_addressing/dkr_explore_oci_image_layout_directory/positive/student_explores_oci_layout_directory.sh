#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-explore-oci-image-layout-directory"

student_exec --step-name "Verify OCI layout files and count blobs" \
  --cmd 'ls -la "$HOME/oci-labs/layout-dir/bundle/oci-layout" "$HOME/oci-labs/layout-dir/bundle/index.json" && ls -1 "$HOME/oci-labs/layout-dir/bundle/blobs/sha256" | wc -l > "$HOME/oci-labs/layout-dir/blob-count.txt" && cat "$HOME/oci-labs/layout-dir/blob-count.txt"' \
  --expect-exit-code 0

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI Image Layout directory explored"
