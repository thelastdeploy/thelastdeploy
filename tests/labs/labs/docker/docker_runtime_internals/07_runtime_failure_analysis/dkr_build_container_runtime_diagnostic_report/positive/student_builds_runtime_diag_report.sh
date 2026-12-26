#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-build-container-runtime-diagnostic-report"

student_exec --step-name "Create runtime diagnostic script" \
  --cmd 'cat << "EOF" > "$HOME/rti-labs/diag-report/rt-diag.sh"
#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:?container name required}"
docker inspect -f "{\"name\":\"{{.Name}}\",\"status\":\"{{.State.Status}}\",\"pid\":{{.State.Pid}},\"exit_code\":{{.State.ExitCode}},\"oom_killed\":{{.State.OOMKilled}}}" "$TARGET"
EOF
chmod +x "$HOME/rti-labs/diag-report/rt-diag.sh"' \
  --expect-exit-code 0

student_exec --step-name "Generate diagnostic report JSON" \
  --cmd '"$HOME/rti-labs/diag-report/rt-diag.sh" rti-diag-target > "$HOME/rti-labs/diag-report/report.json" && cat "$HOME/rti-labs/diag-report/report.json"' \
  --expect-exit-code 0 \
  --expect-stdout-contains '"status":"running"'

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime diagnostic report script verified."
