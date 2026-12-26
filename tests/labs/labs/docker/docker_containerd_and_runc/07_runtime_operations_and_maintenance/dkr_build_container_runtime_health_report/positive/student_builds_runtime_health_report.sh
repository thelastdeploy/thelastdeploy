#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-build-container-runtime-health-report"

student_exec --step-name "Create executable runtime health check script" \
  --cmd 'cat << "EOF" > "$HOME/cr-labs/rt-health/runtime-health.sh"
#!/usr/bin/env bash
set -euo pipefail
docker info >/dev/null
ctr version >/dev/null
runc --version >/dev/null
echo "status=HEALTHY"
EOF
chmod +x "$HOME/cr-labs/rt-health/runtime-health.sh"' \
  --expect-exit-code 0

student_exec --step-name "Run runtime health script and record report" \
  --cmd '"$HOME/cr-labs/rt-health/runtime-health.sh" > "$HOME/cr-labs/rt-health/health-report.txt" && cat "$HOME/cr-labs/rt-health/health-report.txt"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "status=HEALTHY"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime health report script verified."

