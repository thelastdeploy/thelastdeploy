# Software Bill of Materials (SBOM)

A **Software Bill of Materials (SBOM)** is a machine-readable inventory of every OS package, language library, and binary inside a container image. When a zero-day CVE (like Log4j or OpenSSL) is announced, an SBOM lets you answer *"Which deployed images contain package X?"* in seconds—without re-pulling or rescanning every image.

---

## Generating SBOMs with Syft (`anchore/syft:v1.3.0`)

| Format | Flag | Standard Body |
| :--- | :--- | :--- |
| **Syft JSON** | `-o syft-json` | Anchore native format (rich metadata) |
| **CycloneDX** | `-o cyclonedx-json` | OWASP standard (`bomFormat: "CycloneDX"`) |
| **SPDX** | `-o spdx-json` | Linux Foundation / ISO standard (`spdxVersion: "SPDX-2.3"`) |

```bash
docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  anchore/syft:v1.3.0 alpine:3.18.5 -o cyclonedx-json > sbom.cdx.json
```

---

## Lab Tasks

### Task 1: Generate Image SBOM (`dkr-generate-image-sbom`)

1. Start the lab:
   ```bash
   tld start dkr-generate-image-sbom
   ```
2. Generate an SBOM for `sc-sbom-img:1.0` using `anchore/syft:v1.3.0` in `syft-json` format and save it to `$HOME/sc-labs/sbom-gen/sbom.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Export SBOM in CycloneDX Format (`dkr-export-sbom-in-cyclonedx-format`)

1. Start the lab:
   ```bash
   tld start dkr-export-sbom-in-cyclonedx-format
   ```
2. Export a CycloneDX JSON SBOM (`-o cyclonedx-json`) for `sc-cdx-img:1.0` to `$HOME/sc-labs/sbom-cdx/cdx.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Export SBOM in SPDX Format (`dkr-export-sbom-in-spdx-format`)

1. Start the lab:
   ```bash
   tld start dkr-export-sbom-in-spdx-format
   ```
2. Export an SPDX JSON SBOM (`-o spdx-json`) for `sc-spdx-img:1.0` to `$HOME/sc-labs/sbom-spdx/spdx.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Inspect Image SBOM Components (`dkr-inspect-image-sbom-components`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-image-sbom-components
   ```
2. Query the CycloneDX SBOM at `$HOME/sc-labs/sbom-inspect/cdx.json` with `jq` to list all component `<name>@<version>` pairs into `components.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

