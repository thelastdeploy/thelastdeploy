#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 02-image-naming-and-tagging / dkr-use-versioned-image-tags
set -euo pipefail

if docker image inspect reg-svc:latest >/dev/null 2>&1; then
  echo "FAIL: Mutable tag 'reg-svc:latest' still exists."
  exit 1
fi

for tag in reg-svc:1.2.0 reg-svc:1.2; do
  if ! docker image inspect "$tag" >/dev/null 2>&1; then
    echo "FAIL: Expected versioned tag '$tag' not found."
    exit 1
  fi
done

echo "PASS: Versioned image tags created and :latest removed."
exit 0

