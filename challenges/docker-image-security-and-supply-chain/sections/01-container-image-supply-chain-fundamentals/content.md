# Container Image Supply Chain Fundamentals

An image built from a `Dockerfile` often pulls in an OS base image, dozens of system packages, and hundreds of language libraries. Securing the **image supply chain** means verifying *what is inside* an image, *who built it*, and *whether it was tampered with* before deployment.

---

## Supply-Chain Trust Boundaries

```text
[ Source & Base Images ] --> [ Build & Attestation ] --> [ Registry (Digests + Signatures) ] --> [ Policy Gate & Deploy ]
```

| Risk | Why It Happens | Supply-Chain Control |
| :--- | :--- | :--- |
| **Known CVEs in packages** | Outdated base images or dependencies | Vulnerability scanning (e.g., Trivy) |
| **Unknown transitive deps** | Hidden libraries inside images | Software Bill of Materials (SBOM: CycloneDX / SPDX) |
| **Tag mutability / tampering** | `:latest` or `:1.0` overwritten in registry | Immutable `@sha256:...` digests + Cosign signatures |
| **Unverified build origin** | Cannot prove CI built the image | BuildKit SLSA provenance attestations |

---

## Tags vs. Immutable Digests

A tag like `nginx:alpine` is a **mutable pointer**—a registry administrator or compromised CI token can push a different image to the same tag. A **digest** (`nginx@sha256:...`) is a cryptographic SHA-256 hash of the image manifest; any single-byte change produces a completely different digest.

