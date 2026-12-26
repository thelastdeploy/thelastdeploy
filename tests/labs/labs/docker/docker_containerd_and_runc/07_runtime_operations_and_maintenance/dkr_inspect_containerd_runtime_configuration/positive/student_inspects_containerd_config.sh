#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-inspect-containerd-runtime-configuration"

student_exec --step-name "Dump containerd effective configuration" \
  --cmd 'containerd config dump > "$HOME/cr-labs/ctrd-cfg/config.toml" && head -n 10 "$HOME/cr-labs/ctrd-cfg/config.toml"' \
  --expect-exit-code 0 \
  --expect-stdout-contains "version ="

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: containerd runtime configuration dumped and inspected."

