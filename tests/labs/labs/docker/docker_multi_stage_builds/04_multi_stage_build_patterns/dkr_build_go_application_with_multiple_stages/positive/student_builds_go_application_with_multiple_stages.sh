#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Go Application With Multiple Stages
# Module: docker-multi-stage-builds
# Section: 04-multi-stage-build-patterns
# Lab ID: dkr-build-go-application-with-multiple-stages
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-go-application-with-multiple-stages"

# Step 1: Complete Go multi-stage Dockerfile
student_exec \
  --step-name "Update \$HOME/msb-labs/go-app/Dockerfile with builder and alpine runtime stages" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/go-app/Dockerfile\"
FROM golang:1.21-alpine AS builder
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 go build -o /out/app main.go

FROM alpine:3.18.5
COPY --from=builder /out/app /usr/local/bin/app
ENTRYPOINT [\"/usr/local/bin/app\"]
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-go:1.0
student_exec \
  --step-name "Build msb-go:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/go-app\" && docker build -t msb-go:1.0 ." \
  --expect-exit-code 0

# Step 3: Run msb-go:1.0 and verify output
student_exec \
  --step-name "Run msb-go:1.0 and verify go-multistage-ok" \
  --cmd "docker run --rm msb-go:1.0" \
  --expect-exit-code 0 \
  --expect-stdout-contains "go-multistage-ok"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Go multi-stage build compiled and packaged cleanly."
