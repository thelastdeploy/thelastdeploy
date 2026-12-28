#!/bin/bash
# validator.sh — docker-cli-and-command-operations / 03-filtering-docker-resource-output / dkr-filter-images-by-reference
set -euo pipefail

FILE="$HOME/docker-cli/alpine_images.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker images --filter reference='alpine:*' --format '{{.Repository}}:{{.Tag}}' | sort)
ACT=$(tr -d '\r' < "$FILE" | sed '/^$/d' | sort)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: alpine_images.txt mismatch."
  exit 1
fi

echo "PASS: Images filtered by reference accurately."
exit 0

