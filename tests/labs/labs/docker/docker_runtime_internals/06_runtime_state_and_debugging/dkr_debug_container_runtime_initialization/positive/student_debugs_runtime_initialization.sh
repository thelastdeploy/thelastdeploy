#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Debugs Container Runtime Initialization
# Module: docker-runtime-internals
# Section: 06-runtime-state-and-debugging
# Lab ID: dkr-debug-container-runtime-initialization
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-debug-container-runtime-initialization"

# Step 1: Inspect State.Error on rti-init-broken
student_exec \
  --step-name "Inspect State.Error on rti-init-broken" \
  --cmd "docker inspect --format '{{.State.Error}}' rti-init-broken" \
  --expect-exit-code 0 \
  --expect-stdout-contains "permission denied"

# Step 2: Fix Dockerfile with chmod +x / COPY --chmod=0755, build rti-init-img:fixed, and run rti-init-fixed
student_exec \
  --step-name "Fix Dockerfile, build rti-init-img:fixed, and run rti-init-fixed" \
  --cmd "cat <<'EOF' > \$HOME/rti-labs/init-dbg/Dockerfile
FROM alpine:3.18.5
COPY --chmod=0755 entry.sh /usr/local/bin/entry.sh
ENTRYPOINT [\"/usr/local/bin/entry.sh\"]
EOF
docker build -t rti-init-img:fixed \$HOME/rti-labs/init-dbg
docker run --name rti-init-fixed rti-init-img:fixed" \
  --expect-exit-code 0 \
  --expect-stdout-contains "init-ok"

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Container runtime initialization permission failure fixed."
