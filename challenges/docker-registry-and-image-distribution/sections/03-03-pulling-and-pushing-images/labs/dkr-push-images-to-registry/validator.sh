#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 03-pulling-and-pushing-images / dkr-push-images-to-registry
set -euo pipefail

TAGS_JSON=$(curl -sf http://localhost:5000/v2/app/worker/tags/list || true)
if [ -z "$TAGS_JSON" ]; then
  echo "FAIL: Repository 'app/worker' not found in localhost:5000."
  exit 1
fi

if ! echo "$TAGS_JSON" | jq -e '.tags | index("1.0") != null' >/dev/null 2>&1; then
  echo "FAIL: Tag '1.0' not found in registry for 'app/worker'. Got: $TAGS_JSON"
  exit 1
fi

echo "PASS: Image pushed to local registry."
exit 0

