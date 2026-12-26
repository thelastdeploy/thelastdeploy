#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Examines Docker Engine Event Stream
# Module: docker-runtime-internals
# Section: 03-docker-engine-api-and-runtime-interaction
# Lab ID: dkr-examine-docker-engine-event-stream
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-examine-docker-engine-event-stream"

# Step 1: Run short-lived rti-ev-ctr container
student_exec \
  --step-name "Run rti-ev-ctr container" \
  --cmd "docker run --name rti-ev-ctr alpine:3.18.5 echo event-ok" \
  --expect-exit-code 0 \
  --expect-stdout-contains "event-ok"

# Step 2: Capture lifecycle events for rti-ev-ctr to actions.txt
student_exec \
  --step-name "Capture docker events actions to actions.txt" \
  --cmd "sleep 1 && docker events --since 2m --until \"\$(date -u +%Y-%m-%dT%H:%M:%SZ)\" --filter container=rti-ev-ctr --format '{{.Action}}' > \$HOME/rti-labs/events/actions.txt" \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Engine lifecycle event actions (create, start, die) captured."
