#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Configures cAdvisor Monitoring
# Module: docker-monitoring-and-observability
# Section: 04-metrics-and-monitoring-exporters
# Lab ID: dkr-configure-cadvisor-monitoring
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-configure-cadvisor-monitoring"

# Step 1: Start obs-cadvisor container on port 8121
student_exec \
  --step-name "Run obs-cadvisor container" \
  --cmd "docker run -d --name obs-cadvisor -p 8121:8080 -v /:/rootfs:ro -v /var/run:/var/run:ro -v /sys:/sys:ro -v /var/lib/docker/:/var/lib/docker:ro gcr.io/cadvisor/cadvisor:latest" \
  --expect-exit-code 0

# Step 2: Wait for cAdvisor /metrics to respond with cadvisor_version_info
student_exec \
  --step-name "Verify cAdvisor /metrics endpoint" \
  --cmd "for i in \$(seq 1 15); do curl -fsS http://localhost:8121/metrics 2>/dev/null | grep -q 'cadvisor_version_info' && break; sleep 1; done && curl -fsS http://localhost:8121/metrics | grep cadvisor_version_info" \
  --expect-exit-code 0 \
  --expect-stdout-contains "cadvisor_version_info"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: cAdvisor container running and exposing /metrics."

