#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Investigates Image Pull Workflow
# Module: docker-engine-architecture
# Section: 06-docker-engine-component-interactions
# Lab ID: dkr-investigate-image-pull-workflow
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-investigate-image-pull-workflow"

# Step 1: Pull busybox:1.36 image
student_exec \
  --step-name "Pull busybox:1.36 image" \
  --cmd "docker pull busybox:1.36" \
  --expect-exit-code 0 \
  --expect-stdout-contains "busybox:1.36"

# Step 2: Inspect image Id and layer count
student_exec \
  --step-name "Inspect busybox:1.36 metadata" \
  --cmd "docker image inspect busybox:1.36 --format 'image_id={{.Id}} layer_count={{len .RootFS.Layers}}'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "sha256:"

# Step 3: Save image_id and layer_count to pull_workflow.txt
student_exec \
  --step-name "Write pull_workflow.txt" \
  --cmd 'mkdir -p "$HOME/docker-arch" && printf "image_id=%s\nlayer_count=%s\n" "$(docker image inspect busybox:1.36 --format "{{.Id}}")" "$(docker image inspect busybox:1.36 --format "{{len .RootFS.Layers}}")" > "$HOME/docker-arch/pull_workflow.txt"' \
  --expect-exit-code 0

# Step 4: Self-verify pull_workflow.txt
student_exec \
  --step-name "Verify pull_workflow.txt contents" \
  --cmd "cat \"\$HOME/docker-arch/pull_workflow.txt\"" \
  --expect-exit-code 0 \
  --expect-stdout-contains "layer_count="

# Step 5: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: busybox:1.36 pull workflow and image metadata verified."
