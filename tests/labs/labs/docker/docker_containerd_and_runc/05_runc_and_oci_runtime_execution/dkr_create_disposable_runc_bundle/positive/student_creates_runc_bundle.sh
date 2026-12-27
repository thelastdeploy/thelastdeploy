#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-create-disposable-runc-bundle"

student_exec --step-name "Export alpine rootfs into bundle" \
  --cmd 'CID=$(docker create alpine:3.18.5) && docker export "$CID" | tar -xf - -C "$HOME/cr-labs/runc-bundle/rootfs" && docker rm "$CID" && ls -la "$HOME/cr-labs/runc-bundle/rootfs/etc/alpine-release"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "alpine-release"

student_exec --step-name "Generate and configure runc config.json" \
  --cmd 'cd "$HOME/cr-labs/runc-bundle" && runc spec && jq ".process.terminal=false | .process.args=[\"/bin/echo\",\"bundle-ok\"]" config.json > config.tmp && mv config.tmp config.json && jq .process config.json' \
  --expect-exit-code 0 \
  --expect-stdout-contains "bundle-ok"

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: Disposable OCI runc bundle created."
