#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 02-image-naming-and-tagging / dkr-tag-images-for-registry
set -euo pipefail

if ! docker image inspect localhost:5000/platform/alpine:v1 >/dev/null 2>&1; then
  echo "FAIL: Image tag 'localhost:5000/platform/alpine:v1' not found."
  exit 1
fi

BASE_ID=$(docker image inspect alpine:3.18.5 --format '{{.Id}}')
TAG_ID=$(docker image inspect localhost:5000/platform/alpine:v1 --format '{{.Id}}')

if [ "$BASE_ID" != "$TAG_ID" ]; then
  echo "FAIL: 'localhost:5000/platform/alpine:v1' does not point to 'alpine:3.18.5'."
  exit 1
fi

echo "PASS: Image tagged for registry."
exit 0

