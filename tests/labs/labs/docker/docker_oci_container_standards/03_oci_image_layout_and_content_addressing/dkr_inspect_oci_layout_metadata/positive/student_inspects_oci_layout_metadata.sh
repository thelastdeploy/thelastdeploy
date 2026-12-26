#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-oci-layout-metadata"

student_exec --step-name "Extract layout version and index digest" \
  --cmd 'VER=$(jq -r .imageLayoutVersion "$HOME/oci-labs/layout-meta/bundle/oci-layout") && DIG=$(jq -r ".manifests[0].digest" "$HOME/oci-labs/layout-meta/bundle/index.json") && printf "layout_version=%s\nindex_digest=%s\n" "$VER" "$DIG" > "$HOME/oci-labs/layout-meta/meta.txt" && cat "$HOME/oci-labs/layout-meta/meta.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "layout_version="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI layout metadata and index.json inspected."
