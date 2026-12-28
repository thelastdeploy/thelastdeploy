# Deployment and Update Strategies

Production hosts should **never** run `docker compose build` from source code. Instead, CI builds and tests immutable, version-tagged images (`myapp:1.0.0`, `myapp:1.1.0`), pushes them to a registry, and the production host pulls and recreates only the services that changed.

---

## Deploying Prebuilt Images (`--no-build` / `--pull`)

```bash
# Deploy strictly from prebuilt images (fail if an image is missing locally)
docker compose up -d --no-build

# Pull newer images for a mutable tag and recreate only changed services
docker compose pull api
docker compose up -d --no-deps api
```

Key flags for controlled production updates:

| Flag | Purpose |
| :--- | :--- |
| `--no-build` | Guarantees Compose will not attempt to build from source on the prod host |
| `--no-deps` | Updates only the targeted service without restarting or recreating its dependencies |
| `--force-recreate` | Recreates containers even when image/config haven't changed (e.g., after rotating a host secret file) |

---

## Versioned Rollbacks (Not Automatic Transactional Rollback)

Docker Compose does **not** maintain automatic deployment revision history or transactional rollbacks. To roll back a faulty release:

1. Pin service versions explicitly in `.env` or `compose.yaml` (e.g., `APP_VERSION=1.0.0` instead of `:latest`).
2. To roll back from `1.1.0` to `1.0.0`, update the version tag back to `1.0.0` and run `docker compose up -d --no-build`.

---

## Lab Tasks

### Task 1: Deploy Compose Stack from Prebuilt Images (`dkr-deploy-compose-stack-from-prebuilt-images`)

1. Start the lab:
   ```bash
   tld start dkr-deploy-compose-stack-from-prebuilt-images
   ```
2. Update `$HOME/cpd-labs/prebuilt-deploy/compose.yaml` to remove `build:` and use the prebuilt `prebuilt-web:1.0.0` image, then deploy with `docker compose up -d --no-build`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Pull and Recreate Updated Production Services (`dkr-pull-and-recreate-updated-production-services`)

1. Start the lab:
   ```bash
   tld start dkr-pull-and-recreate-updated-production-services
   ```
2. Pull the updated `localhost:5000/prod-svc:1.0` image from the local registry and recreate the `web` service in `$HOME/cpd-labs/pull-recreate` so `http://localhost:8105/` returns `release-v2`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Control Compose Service Recreation (`dkr-control-compose-service-recreation`)

1. Start the lab:
   ```bash
   tld start dkr-control-compose-service-recreation
   ```
2. Update only the `api` service in `$HOME/cpd-labs/control-recreate` using `--no-deps` so `db` keeps its original container ID and uptime.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Roll Back Production Service Image Version (`dkr-roll-back-production-service-image-version`)

1. Start the lab:
   ```bash
   tld start dkr-roll-back-production-service-image-version
   ```
2. Roll back the faulty `v2.0.0` deployment in `$HOME/cpd-labs/rollback-ver` to `v1.0.0` by updating `.env` (`APP_VERSION=1.0.0`) and running `docker compose up -d --no-build`.
3. Validate your solution:
   ```bash
   tld check
   ```

