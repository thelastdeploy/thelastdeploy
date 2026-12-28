#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/ns-ids/shared-net.txt"
P1=$(docker inspect --format '{{.State.Pid}}' nc-base-net)
P2=$(docker inspect --format '{{.State.Pid}}' nc-share-net)
N1=$(readlink "/proc/$P1/ns/net")
N2=$(readlink "/proc/$P2/ns/net")

if [ ! -f "$OUT" ] || ! grep -qxF "base_net=$N1" "$OUT" || ! grep -qxF "shared_net=$N2" "$OUT"; then
  echo "FAIL: $OUT must contain 'base_net=$N1' and 'shared_net=$N2'."
  exit 1
fi

echo "PASS: Shared container network namespace inode verified ($N1)."

