#!/bin/bash
# validator.sh — docker-volumes-and-persistent-data / 03-mounting-volumes-into-containers / dkr-reuse-volume-across-containers
set -euo pipefail

for c in vol-writer vol-reader; do
  if ! docker inspect "$c" >/dev/null 2>&1 || [ "$(docker inspect "$c" --format '{{.State.Running}}')" != "true" ]; then
    echo "FAIL: Container '$c' must exist and be running."
    exit 1
  fi
done

WRITER_M=$(docker inspect vol-writer --format '{{json .Mounts}}')
READER_M=$(docker inspect vol-reader --format '{{json .Mounts}}')

if ! echo "$WRITER_M" | jq -e '.[] | select(.Name=="vol-shared" and .Destination=="/shared" and .RW==true)' >/dev/null 2>&1; then
  echo "FAIL: 'vol-writer' must mount 'vol-shared' at '/shared' read-write."
  exit 1
fi

if ! echo "$READER_M" | jq -e '.[] | select(.Name=="vol-shared" and .Destination=="/shared" and .RW==false)' >/dev/null 2>&1; then
  echo "FAIL: 'vol-reader' must mount 'vol-shared' at '/shared' read-only."
  exit 1
fi

MSG=$(docker exec vol-reader cat /shared/msg.txt 2>/dev/null | tr -d '\r\n' | xargs || true)
if [ "$MSG" != "shared-ok" ]; then
  echo "FAIL: Expected /shared/msg.txt to contain 'shared-ok', got '${MSG:-<missing>}'."
  exit 1
fi

echo "PASS: Volume shared between writer and read-only reader containers."
exit 0

