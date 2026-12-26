#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Diagnoses Compose Service Connectivity
# Module: docker-compose-networking
# Section: 06-compose-networking-diagnostics
# Lab ID: dkr-diagnose-compose-service-connectivity
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-diagnose-compose-service-connectivity"

# Step 1: Update compose.yaml so web connects to both front-net and back-net
student_exec \
  --step-name "Attach web to back-net in \$HOME/cn-labs/diag-conn/compose.yaml" \
  --cmd "cat <<'EOF' > \"\$HOME/cn-labs/diag-conn/compose.yaml\"
name: cn-diag-conn

services:
  web:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks: [front-net, back-net]
  db:
    image: alpine:3.18.5
    command: [\"sh\", \"-c\", \"while true; do nc -l -p 5432; done\"]
    networks: [back-net]

networks:
  front-net:
  back-net:
EOF" \
  --expect-exit-code 0

# Step 2: Re-apply Compose stack and verify web reaches db:5432
student_exec \
  --step-name "Re-apply cn-diag-conn and verify web reaches db:5432" \
  --cmd "cd \"\$HOME/cn-labs/diag-conn\" && docker compose up -d && docker compose -p cn-diag-conn exec -T web nc -zv -w 2 db 5432" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose service connectivity diagnosed and fixed."

