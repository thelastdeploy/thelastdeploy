#!/bin/bash
set -euo pipefail

OUT="$HOME/sw-labs/adv-addr/addr.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

N_ADDR=$(docker info --format '{{.Swarm.NodeAddr}}')
M_ADDR=$(docker node inspect self --format '{{.ManagerStatus.Addr}}' 2>/dev/null || true)
if [[ "$N_ADDR" != "127.0.0.1" || "$M_ADDR" != "127.0.0.1:2377" ]]; then
  echo "FAIL: Expected 127.0.0.1 and 127.0.0.1:2377 (got $N_ADDR / $M_ADDR)."
  exit 1
fi

grep -q "^NODE_ADDR=127.0.0.1$" "$OUT" || { echo "FAIL: NODE_ADDR=127.0.0.1 missing"; exit 1; }
grep -q "^MANAGER_ADDR=127.0.0.1:2377$" "$OUT" || { echo "FAIL: MANAGER_ADDR=127.0.0.1:2377 missing"; exit 1; }

echo "PASS: Swarm advertise address configured."

