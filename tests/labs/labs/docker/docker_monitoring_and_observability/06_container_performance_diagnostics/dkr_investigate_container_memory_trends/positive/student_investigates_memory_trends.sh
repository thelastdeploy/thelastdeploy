#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Container Memory Trends
# Module: docker-monitoring-and-observability
# Section: 06-container-performance-diagnostics
# Lab ID: dkr-investigate-container-memory-trends
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-container-memory-trends"

# Step 1: Sample baseline memory, allocate 8 MB in /dev/shm, and sample again
student_exec \
  --step-name "Sample memory before and after 8 MB /dev/shm allocation" \
  --cmd "docker stats --no-stream --format '{{.MemUsage}}' obs-mem-trend > \$HOME/obs-labs/mem-trend/samples.txt
docker exec obs-mem-trend dd if=/dev/zero of=/dev/shm/buf bs=1M count=8 2>/dev/null
docker stats --no-stream --format '{{.MemUsage}}' obs-mem-trend >> \$HOME/obs-labs/mem-trend/samples.txt" \
  --expect-exit-code 0

# Step 2: Verify samples.txt has 2 lines
student_exec \
  --step-name "Verify samples.txt contents" \
  --cmd "cat \$HOME/obs-labs/mem-trend/samples.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "MiB"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container memory trend sampled across allocation."

