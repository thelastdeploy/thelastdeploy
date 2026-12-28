# Production Configuration and Overrides

In development, running `docker compose up` automatically merges `compose.yaml` with `compose.override.yaml`. In production, relying on implicit `compose.override.yaml` discovery is dangerous because dev bind mounts or debug ports could accidentally leak into production.

Instead, production deployments pass **explicit `-f` file lists**:

```bash
docker compose -f compose.yaml -f compose.prod.yaml up -d
```

When multiple `-f` files are specified, `compose.override.yaml` is **not** loaded automatically—giving you complete control over which layers apply.

---

## Merging and Rendering the Effective Configuration

Before deploying to production, always render and inspect the merged configuration with `docker compose config`:

```bash
docker compose -f compose.yaml -f compose.prod.yaml config > resolved-prod.yaml
```

This catches:

- Syntax errors or missing required environment variables.
- Unexpected port bindings or leftover development bind mounts.
- Incorrect restart policies or resource limits.

---

## Lab Tasks

### Task 1: Create Production Compose Override (`dkr-create-production-compose-override`)

1. Start the lab:
   ```bash
   tld start dkr-create-production-compose-override
   ```
2. Create `$HOME/cpd-labs/prod-override/compose.prod.yaml` setting `restart: unless-stopped` and `APP_ENV=production` for the `api` service, and bring the stack up explicitly using `-f compose.yaml -f compose.prod.yaml`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Merge Production Compose Configurations (`dkr-merge-production-compose-configurations`)

1. Start the lab:
   ```bash
   tld start dkr-merge-production-compose-configurations
   ```
2. Merge `compose.yaml`, `compose.prod.yaml`, and `compose.limits.yaml` in `$HOME/cpd-labs/merge-prod` so `worker` runs with production env, `restart: always`, and memory limit `64m`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Render Effective Production Compose Config (`dkr-render-effective-production-compose-config`)

1. Start the lab:
   ```bash
   tld start dkr-render-effective-production-compose-config
   ```
2. Render the resolved production configuration from `$HOME/cpd-labs/render-prod` using `docker compose -f compose.yaml -f compose.prod.yaml config` into `effective-prod.yaml`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Separate Production and Development Settings (`dkr-separate-production-and-development-settings`)

1. Start the lab:
   ```bash
   tld start dkr-separate-production-and-development-settings
   ```
2. Refactor `$HOME/cpd-labs/sep-dev-prod/compose.yaml` so development-only debug ports and bind mounts move into `compose.override.yaml` while `compose.prod.yaml` keeps production settings, and start the production stack.
3. Validate your solution:
   ```bash
   tld check
   ```

