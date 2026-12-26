#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Inspects Platform-Specific Build Results
# Module: docker-buildx-multi-platform
# Section: 03-platforms-and-cross-platform-builds
# Lab ID: dkr-inspect-platform-specific-build-results
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-inspect-platform-specific-build-results"

# Step 1: Extract bundle.tar and record platform architectures from OCI index
student_exec \
  --step-name "Extract bundle.tar and extract platform list" \
  --cmd "cd \$HOME/bx-labs/inspect-results && mkdir -p extracted && tar -xf bundle.tar -C extracted && python3 - <<'PY' > platforms.txt
import glob, json
plats = set()
for p in glob.glob('extracted/blobs/sha256/*'):
    try:
        with open(p) as f:
            d = json.load(f)
    except Exception:
        continue
    for m in d.get('manifests', []):
        pl = m.get('platform', {})
        if pl.get('os') and pl.get('architecture') and pl.get('architecture') != 'unknown':
            plats.add(f\"{pl['os']}/{pl['architecture']}\")
for pl in sorted(plats):
    print(pl)
PY" \
  --expect-exit-code 0

# Step 2: Verify platforms.txt contents
student_exec \
  --step-name "Verify platforms.txt contents" \
  --cmd "cat \$HOME/bx-labs/inspect-results/platforms.txt" \
  --expect-exit-code 0 \
  --expect-stdout-contains "linux/arm64"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Platform-specific OCI manifests inspected and recorded."

