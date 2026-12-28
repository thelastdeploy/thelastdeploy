# Multi-Platform Image Distribution

Publishing a multi-platform image to a registry creates a single human-friendly tag (for example, `localhost:5000/myapp:1.0`) that serves all supported architectures transparently.

---

## Pushing Multi-Platform Images (`--push`)

With a `docker-container` builder configured with `--driver-opt network=host`, you can build and push to a local registry in one step:

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --push \
  -t localhost:5000/myapp:1.0 .
```

BuildKit uploads each platform's layers and manifest, then writes the top-level OCI Image Index under `:1.0`.

---

## Pulling a Specific Platform Variant (`--platform`)

By default, `docker pull` downloads the variant matching the host CPU. To test or inspect another architecture's variant locally, pass `--platform`:

```bash
docker pull --platform linux/arm64 localhost:5000/myapp:1.0
docker image inspect --format '{{.Os}}/{{.Architecture}}' localhost:5000/myapp:1.0
```

---

## Lab Tasks

### Task 1: Push Multi-Platform Image to Registry (`dkr-push-multi-platform-image-to-registry`)

1. Start the lab:
   ```bash
   tld start dkr-push-multi-platform-image-to-registry
   ```
2. Build `$HOME/bx-labs/push-reg` for `linux/amd64,linux/arm64` and `--push` it to `localhost:5000/app-multi:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Pull Platform-Specific Image Variant (`dkr-pull-platform-specific-image-variant`)

1. Start the lab:
   ```bash
   tld start dkr-pull-platform-specific-image-variant
   ```
2. Pull the `linux/arm64` variant of `localhost:5000/pull-test:1.0` using `docker pull --platform linux/arm64` and verify its recorded architecture in `$HOME/bx-labs/pull-variant/pulled-arch.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Verify Multi-Platform Registry Artifacts (`dkr-verify-multi-platform-registry-artifacts`)

1. Start the lab:
   ```bash
   tld start dkr-verify-multi-platform-registry-artifacts
   ```
2. Query the local registry HTTP API (`http://localhost:5000/v2/_catalog` and `/v2/dist-app/tags/list`) and `imagetools inspect`, saving the verification output to `$HOME/bx-labs/reg-verify/registry-check.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

