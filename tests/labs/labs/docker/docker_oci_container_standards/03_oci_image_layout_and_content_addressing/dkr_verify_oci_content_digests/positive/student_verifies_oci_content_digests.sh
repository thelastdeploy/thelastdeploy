#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-verify-oci-content-digests"

student_exec --step-name "Verify SHA-256 digests and identify tampered blob" \
  --cmd 'for f in "$HOME/oci-labs/verify-digests/bundle/blobs/sha256/"*; do
  name=$(basename "$f")
  actual=$(sha256sum "$f" | awk "{print \$1}")
  if [ "$name" != "$actual" ]; then
    printf "corrupted=%s\n" "$name" > "$HOME/oci-labs/verify-digests/digest-check.txt"
  fi
done
cat "$HOME/oci-labs/verify-digests/digest-check.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "corrupted="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Tampered OCI blob detected via SHA-256 content-addressing check."
