#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-configure-swarm-certificate-rotation"

student_exec --step-name "Configure Swarm certificate rotation to 720h" \
  --cmd 'docker swarm update --cert-expiry 720h && EXP=$(docker info --format "{{.Swarm.Cluster.Spec.CAConfig.NodeCertExpiry}}") && echo "CERT_EXPIRY=$EXP" > "$HOME/swops-labs/cert-rot/expiry.txt" && cat "$HOME/swops-labs/cert-rot/expiry.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "CERT_EXPIRY=720h0m0s"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm certificate rotation interval configured."

