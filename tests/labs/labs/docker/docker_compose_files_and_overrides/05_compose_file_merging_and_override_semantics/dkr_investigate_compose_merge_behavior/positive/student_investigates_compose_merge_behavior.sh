#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Compose Merge Behavior
# Module: docker-compose-files-and-overrides
# Section: 05-compose-file-merging-and-override-semantics
# Lab ID: dkr-investigate-compose-merge-behavior
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-compose-merge-behavior"

# Step 1: Render merged JSON and extract label_a, label_b, label_c, and ports_count
student_exec \
  --step-name "Inspect merged labels and ports and write merge_semantics.txt" \
  --cmd "cd \"\$HOME/cmp-labs/semantics\" && JSON=\$(docker compose -f compose.yaml -f compose.prod.yaml config --format json) && printf 'label_a=%s\nlabel_b=%s\nlabel_c=%s\nports_count=%s\n' \"\$(echo \"\$JSON\" | jq -r '.services.svc.labels.a')\" \"\$(echo \"\$JSON\" | jq -r '.services.svc.labels.b')\" \"\$(echo \"\$JSON\" | jq -r '.services.svc.labels.c')\" \"\$(echo \"\$JSON\" | jq -r '.services.svc.ports | length')\" > \"\$HOME/cmp-labs/merge_semantics.txt\"" \
  --expect-exit-code 0

# Step 2: Self-verify merge_semantics.txt
student_exec \
  --step-name "Verify merge_semantics.txt contents" \
  --cmd "cat \"\$HOME/cmp-labs/merge_semantics.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "ports_count=2"

# Step 3: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Compose mapping vs sequence merge semantics verified."

