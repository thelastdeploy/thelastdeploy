#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Cross-Compiles Go for Multiple Platforms
# Module: docker-buildx-multi-platform
# Section: 04-emulation-and-cross-compilation
# Lab ID: dkr-cross-compile-go-for-multiple-platforms
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-cross-compile-go-for-multiple-platforms"

# Step 1: Complete Dockerfile with GOOS=$TARGETOS GOARCH=$TARGETARCH cross-compilation
student_exec \
  --step-name "Update Dockerfile with Go cross-compilation step" \
  --cmd "cat <<'EOF' > \$HOME/bx-labs/go-cross/Dockerfile
FROM --platform=\$BUILDPLATFORM golang:1.21-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 GOOS=\$TARGETOS GOARCH=\$TARGETARCH go build -o /out/app main.go

FROM alpine:3.18.5
COPY --from=builder /out/app /usr/local/bin/app
ENTRYPOINT [\"/usr/local/bin/app\"]
EOF" \
  --expect-exit-code 0

# Step 2: Build multi-platform OCI archive for linux/amd64 and linux/arm64
student_exec \
  --step-name "Build Go multi-platform OCI archive" \
  --cmd "cd \$HOME/bx-labs/go-cross && docker buildx build --platform linux/amd64,linux/arm64 --output type=oci,dest=./go-multi.tar -t go-cross:1.0 ." \
  --expect-exit-code 0

# Final step: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Go binary cross-compiled for linux/amd64 and linux/arm64."

