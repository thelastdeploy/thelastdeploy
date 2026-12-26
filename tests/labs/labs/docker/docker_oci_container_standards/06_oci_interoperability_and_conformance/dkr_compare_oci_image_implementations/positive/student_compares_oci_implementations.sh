#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-oci-image-implementations"

student_exec --step-name "Compare Docker save and OCI layout directories" \
  --cmd 'ls -la "$HOME/oci-labs/cmp-impl/docker-fmt/manifest.json" "$HOME/oci-labs/cmp-impl/oci-fmt/index.json" && printf "docker_entrypoint=manifest.json\noci_entrypoint=index.json\n" > "$HOME/oci-labs/cmp-impl/comparison.txt" && cat "$HOME/oci-labs/cmp-impl/comparison.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "oci_entrypoint=index.json"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Docker save vs. OCI Image Layout formats compared."

