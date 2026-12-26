#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-validate-oci-runtime-configuration"

student_exec --step-name "Create OCI runtime config.json validator script" \
  --cmd 'cat << "EOF" > "$HOME/oci-labs/rt-validate/validate-oci.sh"
#!/usr/bin/env bash
set -euo pipefail
jq -e ".ociVersion and .root.path and (.process.args | length > 0) and (.linux.namespaces | length > 0)" "${1:?config.json path required}" >/dev/null
EOF
chmod +x "$HOME/oci-labs/rt-validate/validate-oci.sh"' \
  --expect-exit-code 0

student_exec --step-name "Test validator on good and bad configs" \
  --cmd '"$HOME/oci-labs/rt-validate/validate-oci.sh" "$HOME/oci-labs/rt-validate/good-config.json" && ! "$HOME/oci-labs/rt-validate/validate-oci.sh" "$HOME/oci-labs/rt-validate/bad-config.json"' \
  --expect-exit-code 0

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI runtime config.json validator script verified."

