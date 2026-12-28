#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/cert-rot/expiry.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

EXP=$(docker info --format '{{.Swarm.Cluster.Spec.CAConfig.NodeCertExpiry}}')
if [[ "$EXP" != "720h0m0s" ]]; then
  echo "FAIL: Expected NodeCertExpiry=720h0m0s (got $EXP)."
  exit 1
fi

grep -q "^CERT_EXPIRY=720h0m0s$" "$OUT" || { echo "FAIL: CERT_EXPIRY=720h0m0s missing"; exit 1; }

echo "PASS: Swarm certificate rotation interval configured."

