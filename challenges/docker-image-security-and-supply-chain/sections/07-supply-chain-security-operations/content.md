# Supply Chain Security Operations

Operationalizing image supply-chain security means combining every control into a single repeatable release pipeline:

1. **Build & Pin:** Build with a non-root `USER` and push to an approved registry.
2. **Scan:** Run Trivy to verify no unaccepted `CRITICAL` CVEs exist.
3. **Inventory:** Generate a CycloneDX/SPDX SBOM with Syft.
4. **Sign & Verify:** Sign the pushed digest with Cosign and verify the signature before deployment.

---

## Lab Tasks

### Task 1: Build Secure Image Verification Workflow (`dkr-build-secure-image-verification-workflow`)

1. Start the lab:
   ```bash
   tld start dkr-build-secure-image-verification-workflow
   ```
2. Write an executable script `$HOME/sc-labs/verify-wf/verify-image.sh` that checks an image's `Config.User` (non-empty) and verifies its Cosign signature against `cosign.pub`, and run it on `localhost:5000/sc-wf-app:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Investigate Image Supply Chain Risk (`dkr-investigate-image-supply-chain-risk`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-image-supply-chain-risk
   ```
2. Audit the `Dockerfile` and `compose.yaml` in `$HOME/sc-labs/risk-audit` (mutable `:latest` tag + running as root), fix both (`alpine:3.18.5` + `USER 10001:10001`), and record the remediated findings.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Validate Image Security Pipeline (`dkr-validate-image-security-pipeline`)

1. Start the lab:
   ```bash
   tld start dkr-validate-image-security-pipeline
   ```
2. Execute the end-to-end pipeline on `localhost:5000/sc-pipe:1.0` in `$HOME/sc-labs/pipeline`: scan with Trivy (`trivy.json`), export CycloneDX SBOM (`sbom.cdx.json`), sign with Cosign (`cosign.key`), and verify with `cosign.pub`.
3. Validate your solution:
   ```bash
   tld check
   ```

