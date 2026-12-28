#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 05-image-digests-and-distribution / dkr-pull-images-by-digest
set -euo pipefail

DIGEST=$(tr -d '\r\n' < "$HOME/reg-labs/pinned_digest.txt" | xargs)
if [ -z "$DIGEST" ]; then
  echo "FAIL: pinned_digest.txt is empty."
  exit 1
fi

if ! docker image inspect "localhost:5000/dist/pinned@${DIGEST}" >/dev/null 2>&1; then
  echo "FAIL: Image 'localhost:5000/dist/pinned@${DIGEST}' was not pulled locally."
  exit 1
fi

echo "PASS: Image pulled by immutable digest."
exit 0

