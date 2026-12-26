#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Container Resource Dashboard
# Module: docker-monitoring-and-observability
# Section: 05-monitoring-dashboards-and-alerting
# Lab ID: dkr-build-container-resource-dashboard
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-container-resource-dashboard"

# Step 1: Create provisioned Grafana dashboard JSON
student_exec \
  --step-name "Create container-overview.json dashboard" \
  --cmd "cat <<'EOF' > \$HOME/obs-labs/dashboard/dashboards/container-overview.json
{
  \"uid\": \"container-overview\",
  \"title\": \"Container Overview\",
  \"schemaVersion\": 38,
  \"panels\": [
    {
      \"id\": 1,
      \"type\": \"stat\",
      \"title\": \"Targets Up\",
      \"targets\": [{\"expr\": \"up\"}]
    }
  ]
}
EOF" \
  --expect-exit-code 0

# Step 2: Start Grafana and verify dashboard is loaded via /api/search
student_exec \
  --step-name "Start Grafana and verify provisioned dashboard" \
  --cmd "cd \$HOME/obs-labs/dashboard && docker compose up -d && for i in \$(seq 1 20); do curl -fsS 'http://localhost:3001/api/search?query=Container' 2>/dev/null | grep -q 'container-overview' && break; sleep 1; done && curl -fsS 'http://localhost:3001/api/search?query=Container'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "container-overview"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Provisioned Grafana dashboard loaded and verified."

