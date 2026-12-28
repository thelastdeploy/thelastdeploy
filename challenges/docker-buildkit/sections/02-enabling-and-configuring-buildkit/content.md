# Enabling and Configuring BuildKit

Before using BuildKit features such as cache mounts, secrets, and custom frontends, you need to know how BuildKit is enabled, how builder instances are managed, and how to inspect their configuration.

---

## Enabling BuildKit for `docker build`

There are three ways BuildKit is enabled in Docker environments:

1. **Default in modern Docker CLI:** Modern Docker Engine (`23.0+`) routes `docker build` through `docker buildx build`, which uses BuildKit automatically.
2. **Per-command environment variable:**
   ```bash
   DOCKER_BUILDKIT=1 docker build -t myapp:1.0 .
   ```
3. **Daemon-wide configuration (`/etc/docker/daemon.json`):**
   ```json
   {
     "features": {
       "buildkit": true
     }
   }
   ```

To verify that a build used BuildKit, look for the structured `#1 [internal] load build definition from Dockerfile` step output instead of legacy `Step 1/N : ...` lines.

---

## Managing Builder Instances with `docker buildx`

A **builder instance** is a named BuildKit environment backed by a driver:

```bash
# List all configured builders and see which one is active (*)
docker buildx ls

# Create a new builder instance
docker buildx create --name dev-builder --driver docker

# Switch the active default builder
docker buildx use dev-builder

# Inspect builder status, endpoints, and supported platforms
docker buildx inspect --bootstrap
```

| Driver | Description | Best For |
| :--- | :--- | :--- |
| `docker` | Uses the BuildKit engine bundled inside `dockerd` | Fast local builds, zero extra containers |
| `docker-container` | Runs BuildKit inside a dedicated container | Advanced cache exports (`type=local`, `type=registry`), multi-platform builds |

---

## Lab Tasks

### Task 1: Enable BuildKit for Docker Build (`dkr-enable-buildkit-for-docker-build`)

1. Start the lab:
   ```bash
   tld start dkr-enable-buildkit-for-docker-build
   ```
2. Navigate to `$HOME/bk-labs/enable-bk`, build the `bk-hello:1.0` image with BuildKit enabled (`DOCKER_BUILDKIT=1`), and save the plain build log to `$HOME/bk-labs/enable-bk/build.log`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure BuildKit Builder Instance (`dkr-configure-buildkit-builder-instance`)

1. Start the lab:
   ```bash
   tld start dkr-configure-buildkit-builder-instance
   ```
2. Create a BuildKit builder instance named `bk-dev-builder` using the `docker` driver and set it as the active builder.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect BuildKit Build Configuration (`dkr-inspect-buildkit-build-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-buildkit-build-configuration
   ```
2. Inspect the active builder and write its driver and status summary to `$HOME/bk-labs/inspect-bk/builder-info.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

