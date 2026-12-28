#!/bin/bash
set -euo pipefail

OUT="$HOME/on-labs/enc-compare/compare.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

P_MTU=$(docker exec on-cmp-plain-ctr cat /sys/class/net/eth0/mtu 2>/dev/null || true)
E_MTU=$(docker exec on-cmp-enc-ctr cat /sys/class/net/eth0/mtu 2>/dev/null || true)
if [[ -z "$P_MTU" || -z "$E_MTU" ]]; then
  echo "FAIL: Containers are not running."
  exit 1
fi

grep -q "^PLAIN_MTU=$P_MTU$" "$OUT" || { echo "FAIL: PLAIN_MTU mismatch (expected $P_MTU)"; exit 1; }
grep -q "^ENC_MTU=$E_MTU$" "$OUT" || { echo "FAIL: ENC_MTU mismatch (expected $E_MTU)"; exit 1; }
grep -q "^ENC_OPTION_PRESENT=true$" "$OUT" || { echo "FAIL: ENC_OPTION_PRESENT=true missing"; exit 1; }

echo "PASS: Encrypted and unencrypted overlay comparison verified."

