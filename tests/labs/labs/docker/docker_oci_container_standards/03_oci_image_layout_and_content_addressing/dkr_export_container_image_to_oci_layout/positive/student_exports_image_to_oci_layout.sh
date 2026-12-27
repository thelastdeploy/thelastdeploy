#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-export-container-image-to-oci-layout"

student_exec --step-name "Build and unpack OCI Image Layout" \
  --cmd 'cd "$HOME/oci-labs/export-oci" && docker buildx build --output type=oci,dest=./oci-out.tar . && tar -xf oci-out.tar -C oci-out && ls -la oci-out' \
  --expect-exit-code 0 \
  --expect-stdout-contains "oci-layout"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container image exported and unpacked to OCI Image Layout."
