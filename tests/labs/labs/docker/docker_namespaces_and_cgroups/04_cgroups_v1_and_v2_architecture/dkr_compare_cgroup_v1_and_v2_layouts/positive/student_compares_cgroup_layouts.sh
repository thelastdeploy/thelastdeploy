#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-compare-cgroup-v1-and-v2-layouts"

student_exec --step-name "Record Docker CgroupVersion and /sys/fs/cgroup filesystem type" \
  --cmd 'DV=$(docker info --format "{{.CgroupVersion}}") && FST=$(stat -fc %T /sys/fs/cgroup) && printf "docker_cgroup_version=%s\nfs_type=%s\n" "$DV" "$FST" > "$HOME/nc-labs/cg-cmp/layout.txt" && cat "$HOME/nc-labs/cg-cmp/layout.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "docker_cgroup_version="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Cgroup layout verified"

