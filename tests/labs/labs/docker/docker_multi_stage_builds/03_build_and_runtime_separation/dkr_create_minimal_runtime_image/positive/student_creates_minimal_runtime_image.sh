#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Creates Minimal Runtime Image
# Module: docker-multi-stage-builds
# Section: 03-build-and-runtime-separation
# Lab ID: dkr-create-minimal-runtime-image
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-create-minimal-runtime-image"

# Step 1: Add FROM scratch stage copying /bin/busybox from prep
student_exec \
  --step-name "Update \$HOME/msb-labs/minimal-runtime/Dockerfile with FROM scratch stage" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/minimal-runtime/Dockerfile\"
FROM busybox:1.36-musl AS prep

FROM scratch
COPY --from=prep /bin/busybox /busybox
ENTRYPOINT [\"/busybox\", \"echo\", \"minimal-ok\"]
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-minimal:1.0
student_exec \
  --step-name "Build msb-minimal:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/minimal-runtime\" && docker build -t msb-minimal:1.0 ." \
  --expect-exit-code 0

# Step 3: Run msb-minimal:1.0 and verify output
student_exec \
  --step-name "Run msb-minimal:1.0 and verify minimal-ok output" \
  --cmd "docker run --rm msb-minimal:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "minimal-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Minimal FROM scratch runtime image built and verified."
