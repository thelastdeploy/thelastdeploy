#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Audits Container Runtime Security Settings
# Module: docker-container-hardening
# Section: 07-container-hardening-assessment
# Lab ID: dkr-audit-container-runtime-security-settings
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-audit-container-runtime-security-settings"

# Step 1: Export runtime security audit JSON for hrd-audit-app
student_exec \
  --step-name "Export runtime security JSON to runtime-audit.json" \
  --cmd "docker inspect --format '{\"user\":\"{{.Config.User}}\",\"privileged\":{{.HostConfig.Privileged}},\"read_only\":{{.HostConfig.ReadonlyRootfs}},\"cap_drop\":{{json .HostConfig.CapDrop}}}' hrd-audit-app > \$HOME/hrd-labs/audit/runtime-audit.json" \
  --expect-exit-code 0

# Step 2: Verify runtime-audit.json contents with jq
student_exec \
  --step-name "Verify runtime-audit.json contents" \
  --cmd "jq -e '.read_only == true' \$HOME/hrd-labs/audit/runtime-audit.json" \
  --expect-exit-code 0 \
  --expect-stdout-contains "true"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime security settings audited."

