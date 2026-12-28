## Environment-Specific Compose Configuration

By parameterizing a single `compose.yaml` with `${VAR:-default}` expressions and pairing it with environment-specific `.env` files (`dev.env`, `staging.env`, `prod.env`), you can deploy the exact same Compose definition across environments without duplicating YAML files.

---

## 1. Switching Environments via `--env-file`

```bash
docker compose -p ce-dev --env-file dev.env up -d
docker compose -p ce-prod --env-file prod.env up -d
```

---

## Lab Tasks

### Task 1: Configure development environment values (`dkr-configure-development-environment-values`)

1. Start the lab:

   ```bash
   tld start dkr-configure-development-environment-values
   ```

2. `$HOME/ce-labs/env-dev/compose.yaml` is parameterized with `${APP_ENV}`, `${LOG_LEVEL}`, and `${HOST_PORT}`.
3. Create `$HOME/ce-labs/env-dev/dev.env` setting `APP_ENV=development`, `LOG_LEVEL=debug`, and `HOST_PORT=8094`, then start project `ce-dev` in detached mode using `dev.env`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure production environment values (`dkr-configure-production-environment-values`)

1. Start the lab:

   ```bash
   tld start dkr-configure-production-environment-values
   ```

2. `$HOME/ce-labs/env-prod/compose.yaml` is parameterized with `${APP_ENV}`, `${LOG_LEVEL}`, and `${RESTART_POLICY}`.
3. Create `$HOME/ce-labs/env-prod/prod.env` setting `APP_ENV=production`, `LOG_LEVEL=warn`, and `RESTART_POLICY=always`, then start project `ce-prod` in detached mode using `prod.env`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Switch Compose configuration between environments (`dkr-switch-compose-configuration-between-environments`)

1. Start the lab:

   ```bash
   tld start dkr-switch-compose-configuration-between-environments
   ```

2. `$HOME/ce-labs/switch/` contains `compose.yaml`, `dev.env`, and `staging.env`.
3. Render `compose.yaml` in JSON format with `dev.env` to `$HOME/ce-labs/switch_dev.json` and with `staging.env` to `$HOME/ce-labs/switch_staging.json`.
4. Validate your solution:

   ```bash
   tld check
   ```

