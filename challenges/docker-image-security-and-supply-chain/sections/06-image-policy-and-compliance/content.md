# Image Policy and Compliance

Supply-chain tools only prevent risky deployments when enforced by an **image acceptance policy**:

- **Zero `CRITICAL` vulnerabilities** with available fixes
- **Non-root default `USER`** in image metadata
- **Pinned immutable digest** or approved registry source
- **Valid SBOM / signature** attached

Automating these checks in CI/CD produces an auditable pass/fail compliance report for every release.

---

## Lab Tasks

### Task 1: Define Container Image Security Policy (`dkr-define-container-image-security-policy`)

1. Start the lab:
   ```bash
   tld start dkr-define-container-image-security-policy
   ```
2. Create `$HOME/sc-labs/policy-def/policy.json` specifying `max_critical: 0`, `require_non_root: true`, and `allowed_registries: ["localhost:5000"]`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Evaluate Image Against Security Policy (`dkr-evaluate-image-against-security-policy`)

1. Start the lab:
   ```bash
   tld start dkr-evaluate-image-against-security-policy
   ```
2. Evaluate `sc-pol-good:1.0` and `sc-pol-bad:1.0` (`USER root` / empty user) against the non-root user policy and record `sc-pol-good=PASS` and `sc-pol-bad=FAIL` in `$HOME/sc-labs/policy-eval/results.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Build Image Compliance Report (`dkr-build-image-compliance-report`)

1. Start the lab:
   ```bash
   tld start dkr-build-image-compliance-report
   ```
2. Aggregate the scan and user metadata in `$HOME/sc-labs/compliance/inputs.json` into `$HOME/sc-labs/compliance/compliance-report.json` with `status: "NON_COMPLIANT"` and `critical_count: 1`.
3. Validate your solution:
   ```bash
   tld check
   ```

