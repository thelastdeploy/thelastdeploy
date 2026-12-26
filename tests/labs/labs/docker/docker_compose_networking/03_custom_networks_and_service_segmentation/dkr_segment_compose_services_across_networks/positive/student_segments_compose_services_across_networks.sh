#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Segments Compose Services Across Networks
# Module: docker-compose-networking
# Section: 03-custom-networks-and-service-segmentation
# Lab ID: dkr-segment-compose-services-across-networks
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-segment-compose-services-across-networks"

# Step 1: Write compose.yaml segmenting proxy and db across frontend-net and backend-net
student_exec \
  --step-name "Create \$HOME/cn-labs/segment/compose.yaml with frontend-net and backend-net" \
  --cmd "mkdir -p \"\$HOME/cn-labs/segment\" && cat <<'EOF' > \"\$HOME/cn-labs/segment/compose.yaml\"
name: cn-segment

services:
  proxy:
    image: alpine:3.18.5
    command: [\"sleep\", \"1000\"]
    networks:
      - frontend-net
  db:
    image: alpine:3.18.5
    command: [\"nc\", \"-lk\", \"-p\", \"5432\"]
    networks:
      - backend-net

networks:
  frontend-net:
    driver: bridge
  backend-net:
    driver: bridge
EOF" \
  --expect-exit-code 0

# Step 2: Start project and verify proxy cannot reach db:5432
student_exec \
  --step-name "Start cn-segment and confirm proxy is isolated from db:5432" \
  --cmd "cd \"\$HOME/cn-labs/segment\" && docker compose up -d && if docker compose exec -T proxy nc -zv -w 2 db 5432 >/dev/null 2>&1; then exit 1; fi" \
  --expect-exit-code 0

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose services segmented with verified isolation."

