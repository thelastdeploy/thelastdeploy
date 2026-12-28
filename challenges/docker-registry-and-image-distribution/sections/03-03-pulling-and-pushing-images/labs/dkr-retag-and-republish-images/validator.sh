#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 03-pulling-and-pushing-images / dkr-retag-and-republish-images
set -euo pipefail

TAGS_JSON=$(curl -sf http://localhost:5000/v2/app/api/tags/list || true)
if [ -z "$TAGS_JSON" ]; then
  echo "FAIL: Repository 'app/api' not found in localhost:5000."
  exit 1
fi

if ! echo "$TAGS_JSON" | jq -e '(.tags | index("1.0") != null) and (.tags | index("1.1") != null)' >/dev/null 2>&1; then
  echo "FAIL: Expected both '1.0' and '1.1' in registry for 'app/api'. Got: $TAGS_JSON"
  exit 1
fi

echo "PASS: Image retagged and republished as 1.1."
exit 0

