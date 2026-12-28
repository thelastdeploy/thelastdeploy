#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 03-pulling-and-pushing-images / dkr-pull-images-from-registry
set -euo pipefail

if ! docker image inspect localhost:5000/demo/alpine:3.18.5 >/dev/null 2>&1; then
  echo "FAIL: Image 'localhost:5000/demo/alpine:3.18.5' was not pulled locally."
  exit 1
fi

echo "PASS: Image pulled from local registry."
exit 0

