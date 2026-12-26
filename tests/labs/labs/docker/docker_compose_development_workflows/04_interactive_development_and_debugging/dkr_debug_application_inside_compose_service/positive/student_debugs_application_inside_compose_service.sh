#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Application Inside Compose Service
# Module: docker-compose-development-workflows
# Section: 04-interactive-development-and-debugging
# Lab ID: dkr-debug-application-inside-compose-service
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-application-inside-compose-service"

# Step 1: Start stack and inspect web container filesystem to diagnose wrong mount target
student_exec \
  --step-name "Start debug-app and inspect /usr/share/nginx/html inside web" \
  --cmd "cd \"\$HOME/cdw-labs/debug-app\" && docker compose up -d && docker compose exec -T web ls -la /usr/share/nginx/html" \
  --expect-exit-code 0

# Step 2: Fix mount target in compose.yaml and recreate service
student_exec \
  --step-name "Fix volume mount path in compose.yaml and recreate web" \
  --cmd "cd \"\$HOME/cdw-labs/debug-app\" && sed -i 's|/srv/wrong-html|/usr/share/nginx/html|' compose.yaml && docker compose up -d" \
  --expect-exit-code 0

# Step 3: Verify http://localhost:8094/ serves debug-ok
student_exec \
  --step-name "Verify http://localhost:8094/ returns debug-ok" \
  --cmd "curl -fsS http://localhost:8094/" \
  --expect-exit-code 0 \
  --expect-stdout-contains "debug-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Service 'web' is serving 'debug-ok' from the fixed mount path."

