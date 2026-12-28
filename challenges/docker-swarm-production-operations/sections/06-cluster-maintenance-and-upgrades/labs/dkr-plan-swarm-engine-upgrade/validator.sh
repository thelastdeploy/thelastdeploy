#!/bin/bash
set -euo pipefail

OUT="$HOME/swops-labs/upgrade-plan/plan.txt"
if [[ ! -f "$OUT" ]]; then
  echo "FAIL: $OUT does not exist."
  exit 1
fi

VER=$(docker node inspect self -f '{{.Description.Engine.EngineVersion}}')
grep -q "^CURRENT_ENGINE_VERSION=$VER$" "$OUT" || { echo "FAIL: CURRENT_ENGINE_VERSION mismatch (expected $VER)"; exit 1; }
grep -q "^STEP_1=backup_manager_state$" "$OUT" || { echo "FAIL: STEP_1=backup_manager_state missing"; exit 1; }
grep -q "^STEP_2=upgrade_workers_first$" "$OUT" || { echo "FAIL: STEP_2=upgrade_workers_first missing"; exit 1; }
grep -q "^STEP_3=upgrade_secondary_managers$" "$OUT" || { echo "FAIL: STEP_3=upgrade_secondary_managers missing"; exit 1; }
grep -q "^STEP_4=upgrade_leader_manager_last$" "$OUT" || { echo "FAIL: STEP_4=upgrade_leader_manager_last missing"; exit 1; }

echo "PASS: Swarm Engine upgrade plan verified."

