#!/bin/bash
# validator.sh — docker-registry-and-image-distribution / 05-image-digests-and-distribution / dkr-inspect-image-digests
set -euo pipefail

FILE="$HOME/reg-labs/image_digest.txt"

if [ ! -f "$FILE" ] || [ ! -s "$FILE" ]; then
  echo "FAIL: $FILE not found or is empty."
  exit 1
fi

EXP=$(docker image inspect localhost:5000/dist/alpine:1.0 --format '{{range .RepoDigests}}{{println .}}{{end}}' | grep '^localhost:5000/dist/alpine@' | head -n1 || true)
if [ -z "$EXP" ]; then
  EXP=$(docker image inspect localhost:5000/dist/alpine:1.0 --format '{{index .RepoDigests 0}}')
fi
ACT=$(tr -d '\r\n' < "$FILE" | xargs)

if [ "$ACT" != "$EXP" ]; then
  echo "FAIL: Expected '$EXP', got '$ACT'."
  exit 1
fi

echo "PASS: Image RepoDigest inspected and recorded."
exit 0

