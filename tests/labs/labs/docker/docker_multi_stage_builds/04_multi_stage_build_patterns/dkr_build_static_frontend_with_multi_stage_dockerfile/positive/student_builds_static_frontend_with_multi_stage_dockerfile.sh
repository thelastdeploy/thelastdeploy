#!/usr/bin/env bash
# ==============================================================================
# Positive Test Journey: Student Builds Static Frontend With Multi-Stage Dockerfile
# Module: docker-multi-stage-builds
# Section: 04-multi-stage-build-patterns
# Lab ID: dkr-build-static-frontend-with-multi-stage-dockerfile
# ==============================================================================
set -euo pipefail

LAB_ID="dkr-build-static-frontend-with-multi-stage-dockerfile"

# Step 1: Add nginx:alpine runtime stage copying /dist from assets
student_exec \
  --step-name "Update \$HOME/msb-labs/frontend-app/Dockerfile with nginx:alpine runtime stage" \
  --cmd "cat <<'EOF' > \"\$HOME/msb-labs/frontend-app/Dockerfile\"
FROM alpine:3.18.5 AS assets
WORKDIR /src
COPY index.html.tmpl .
RUN mkdir -p /dist && cp index.html.tmpl /dist/index.html

FROM nginx:alpine
COPY --from=assets /dist /usr/share/nginx/html
EOF" \
  --expect-exit-code 0

# Step 2: Build msb-frontend:1.0
student_exec \
  --step-name "Build msb-frontend:1.0 image" \
  --cmd "cd \"\$HOME/msb-labs/frontend-app\" && docker build -t msb-frontend:1.0 ." \
  --expect-exit-code 0

# Step 3: Verify index.html and absence of /src/index.html.tmpl
student_exec \
  --step-name "Verify /usr/share/nginx/html/index.html in msb-frontend:1.0" \
  --cmd "docker run --rm msb-frontend:1.0 sh -c 'cat /usr/share/nginx/html/index.html && ! test -e /src/index.html.tmpl'" \
  --expect-exit-code 0 \
  --expect-stdout-contains "<h1>Frontend v2.0</h1>"

# Step 4: Validate solution via tld check
student_exec \
  --step-name "Run tld check validation" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Static frontend multi-stage build verified."
