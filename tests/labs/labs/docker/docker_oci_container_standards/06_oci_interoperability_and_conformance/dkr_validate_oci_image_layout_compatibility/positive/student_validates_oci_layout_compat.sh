#!/usr/bin/env bash
set -euo pipefail

LAB_ID="dkr-validate-oci-image-layout-compatibility"

student_exec --step-name "Create OCI layout conformance validator script" \
  --cmd 'cat << "EOF" > "$HOME/oci-labs/layout-compat/check-layout.sh"
#!/usr/bin/env bash
set -euo pipefail
DIR="${1:?layout directory required}"
[ -d "$DIR/blobs/sha256" ]
jq -e ".imageLayoutVersion == \"1.0.0\"" "$DIR/oci-layout" >/dev/null
jq -e ".schemaVersion == 2" "$DIR/index.json" >/dev/null
EOF
chmod +x "$HOME/oci-labs/layout-compat/check-layout.sh"' \
  --expect-exit-code 0

student_exec --step-name "Test conformance script on valid and invalid layouts" \
  --cmd '"$HOME/oci-labs/layout-compat/check-layout.sh" "$HOME/oci-labs/layout-compat/valid-oci" && ! "$HOME/oci-labs/layout-compat/check-layout.sh" "$HOME/oci-labs/layout-compat/invalid-oci"' \
  --expect-exit-code 0

student_exec --step-name "Verify lab check passes" \
  --cmd "tld check" \
  --expect-exit-code 0 \
  --expect-stdout-contains "PASS: OCI Image Layout compatibility validator verified."

