#!/usr/bin/env bash
set -euo pipefail

OUT="$HOME/nc-labs/cg-cmp/layout.txt"
DV=$(docker info --format '{{.CgroupVersion}}')
FST=$(stat -fc %T /sys/fs/cgroup)

if [ ! -f "$OUT" ] || ! grep -qx "docker_cgroup_version=$DV" "$OUT" || ! grep -qx "fs_type=$FST" "$OUT"; then
  echo "FAIL: $OUT must contain 'docker_cgroup_version=$DV' and 'fs_type=$FST'."
  exit 1
fi

echo "PASS: Cgroup layout verified ($DV / $FST)."

