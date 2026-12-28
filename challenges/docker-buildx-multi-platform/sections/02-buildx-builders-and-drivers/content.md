# Buildx Builders and Drivers

Buildx decouples **what** you build from **where** BuildKit runs through **builder instances** and **drivers**.

---

## Comparing Buildx Drivers

| Driver | How It Runs | Multi-Platform Support | Local Registry Networking |
| :--- | :--- | :--- | :--- |
| `docker` | Uses BuildKit embedded in `dockerd` | Limited (classic store cannot export multi-arch) | Shares host/daemon network |
| `docker-container` | Runs BuildKit inside a dedicated container | **Full** (`amd64`, `arm64`, OCI indexes, `mode=max` cache) | Isolated unless `--driver-opt network=host` is set |
| `remote` | Connects to an external `buildkitd` endpoint | **Full** | Depends on remote endpoint |

---

## Creating and Switching Builders

```bash
# Create a docker-container builder with host networking (needed for localhost:5000 registries)
docker buildx create \
  --name mp-builder \
  --driver docker-container \
  --driver-opt network=host \
  --use

# Bootstrap the builder container and inspect its platforms
docker buildx inspect --bootstrap

# Switch back to another builder
docker buildx use default
```

> [!TIP]
> Passing `--driver-opt network=host` to a `docker-container` builder allows BuildKit inside the container to reach a local registry running on `localhost:5000` on the host.

---

## Lab Tasks

### Task 1: Create Buildx Builder (`dkr-create-buildx-builder`)

1. Start the lab:
   ```bash
   tld start dkr-create-buildx-builder
   ```
2. Create and bootstrap a `docker-container` Buildx builder named `mp-container-builder` with `--driver-opt network=host`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect Buildx Builder Drivers (`dkr-inspect-buildx-builder-drivers`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-buildx-builder-drivers
   ```
2. Inspect both the `default` builder and `mp-inspect-builder` (`docker-container`) and save a driver comparison summary to `$HOME/bx-labs/drivers/driver-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Switch Buildx Builder Instance (`dkr-switch-buildx-builder-instance`)

1. Start the lab:
   ```bash
   tld start dkr-switch-buildx-builder-instance
   ```
2. Switch the active Buildx builder from `default` to `mp-switch-target` and verify with `docker buildx ls`.
3. Validate your solution:
   ```bash
   tld check
   ```

