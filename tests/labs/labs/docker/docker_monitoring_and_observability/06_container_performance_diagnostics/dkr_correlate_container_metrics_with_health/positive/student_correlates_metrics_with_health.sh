#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Correlates Container Metrics with Health
# Module: docker-monitoring-and-observability
# Section: 06-container-performance-diagnostics
# Lab ID: dkr-correlate-container-metrics-with-health
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-correlate-container-metrics-with-health"

# Step 1: Wait for healthy status and combine health + docker stats into correlation.txt
student_exec \
  --step-name "Correlate health status and docker stats for obs-corr-app" \
  --cmd "for i in \$(seq 1 10); do [ \"\$(docker inspect --format '{{.State.Health.Status}}' obs-corr-app)\" = 'healthy' ] && break; sleep 1; done
docker inspect --format 'health={{.State.Health.Status}}' obs-corr-app > \$HOME/obs-labs/correlate/correlation.txt
docker stats --no-stream --format '{{.Name}} {{.CPUPerc}} {{.MemUsage}}' obs-corr-app >> \$HOME/obs-labs/correlate/correlation.txt" \
  --expect-exit-code 0

# Step 2: Verify correlation.txt contents
student_exec \
  --step-name "Verify correlation.txt contents" \
  --cmd "cat \$HOME/obs-labs/correlate/correlation.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "healthy"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container health status and resource metrics correlated."

