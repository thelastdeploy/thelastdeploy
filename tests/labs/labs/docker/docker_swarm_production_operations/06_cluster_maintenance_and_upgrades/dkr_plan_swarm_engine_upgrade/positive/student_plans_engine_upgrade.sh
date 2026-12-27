#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-plan-swarm-engine-upgrade"

student_exec --step-name "Inspect Engine version and write rolling upgrade plan" \
  --cmd 'VER=$(docker node inspect self -f "{{.Description.Engine.EngineVersion}}")
cat << EOF > "$HOME/swops-labs/upgrade-plan/plan.txt"
CURRENT_ENGINE_VERSION=$VER
STEP_1=backup_manager_state
STEP_2=upgrade_workers_first
STEP_3=upgrade_secondary_managers
STEP_4=upgrade_leader_manager_last
EOF
cat "$HOME/swops-labs/upgrade-plan/plan.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "STEP_4=upgrade_leader_manager_last"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Swarm Engine upgrade plan verified."

