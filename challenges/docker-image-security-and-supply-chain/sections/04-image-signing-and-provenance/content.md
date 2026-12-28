# Image Signing and Provenance

Scanning an image tells you *what packages are inside*, but **signing and provenance** tell you *who built it* and *whether it was modified after build*.

---

## Signing Images with Cosign (`gcr.io/projectsigstore/cosign:v2.2.4`)

Cosign stores cryptographic signatures as OCI artifacts alongside the image in a container registry:

```bash
# Generate a disposable key pair (empty passphrase for lab automation)
docker run --rm -e COSIGN_PASSWORD="" -v "$PWD:/keys" -w /keys \
  gcr.io/projectsigstore/cosign:v2.2.4 generate-key-pair

# Sign an image in a local registry
docker run --rm --network host -e COSIGN_PASSWORD="" -v "$PWD:/keys" \
  gcr.io/projectsigstore/cosign:v2.2.4 sign --yes --key /keys/cosign.key --allow-insecure-registry localhost:5000/myapp:1.0

# Verify signature with the public key
docker run --rm --network host -v "$PWD:/keys" \
  gcr.io/projectsigstore/cosign:v2.2.4 verify --key /keys/cosign.pub --allow-insecure-registry localhost:5000/myapp:1.0
```

---

## BuildKit Provenance Attestations

BuildKit can automatically attach **SLSA provenance** and **SBOM** attestations when building with a `docker-container` builder:

```bash
docker buildx build --provenance=mode=max --push -t localhost:5000/myapp:1.0 .
docker buildx imagetools inspect localhost:5000/myapp:1.0
```

---

## Lab Tasks

### Task 1: Sign Container Image with Cosign (`dkr-sign-container-image-with-cosign`)

1. Start the lab:
   ```bash
   tld start dkr-sign-container-image-with-cosign
   ```
2. Generate a disposable Cosign key pair in `$HOME/sc-labs/cosign-sign` and sign `localhost:5000/sc-signed:1.0` in the local registry.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Verify Container Image Signature (`dkr-verify-container-image-signature`)

1. Start the lab:
   ```bash
   tld start dkr-verify-container-image-signature
   ```
2. Verify `localhost:5000/sc-verified:1.0` against `$HOME/sc-labs/cosign-verify/cosign.pub` using Cosign and save the verification JSON output to `verify-result.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Generate Image Build Attestation (`dkr-generate-image-build-attestation`)

1. Start the lab:
   ```bash
   tld start dkr-generate-image-build-attestation
   ```
2. Build and push `localhost:5000/sc-provenance:1.0` with `--provenance=true` using the active `docker-container` builder.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Verify Image Build Provenance (`dkr-verify-image-build-provenance`)

1. Start the lab:
   ```bash
   tld start dkr-verify-image-build-provenance
   ```
2. Inspect `localhost:5000/sc-prov-check:1.0` with `docker buildx imagetools inspect --format '{{json .Provenance}}'` and save the provenance JSON to `$HOME/sc-labs/prov-verify/provenance.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

