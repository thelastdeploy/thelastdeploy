## Compose Profiles and Optional Services

**Compose `profiles:`** control **which optional services are enabled** when `docker compose up` runs.

> **Important distinction:** Profiles are for toggling optional service groups (such as debuggers, admin UIs, seed jobs, or monitoring sidecars)—they are **not** a substitute for environment-specific configuration values (which belong in `.env` / `--env-file` and overrides).

---

## 1. How `profiles:` Work

- Services **without** a `profiles:` list are always enabled by default.
- Services **with** `profiles: ["debug"]` only start when `--profile debug` (or `COMPOSE_PROFILES=debug`) is passed.

```yaml
services:
  web:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
  debug-tools:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    profiles: ["debug"]
```

```bash
# Starts only web
docker compose up -d

# Starts web AND debug-tools
docker compose --profile debug up -d
```

---

## Lab Tasks

### Task 1: Define Compose service profiles (`dkr-define-compose-service-profiles`)

1. Start the lab:

   ```bash
   tld start dkr-define-compose-service-profiles
   ```

2. In `$HOME/ce-labs/profiles/compose.yaml`, set `name: ce-profiles` and define:
   - `web` (`alpine:3.18.5`, `command: ["sleep", "1000"]`, no profile)
   - `debug-tools` (`alpine:3.18.5`, `command: ["sleep", "1000"]`, `profiles: ["debug"]`)
3. Start the project in detached mode without activating any profile so only `web` starts.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Activate Compose profiles (`dkr-activate-compose-profiles`)

1. Start the lab:

   ```bash
   tld start dkr-activate-compose-profiles
   ```

2. `$HOME/ce-labs/act-prof/compose.yaml` defines `api` (no profile) and `metrics` (`profiles: ["monitoring"]`).
3. Start the project in detached mode with the `monitoring` profile enabled so both `api` and `metrics` run.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Run selective Compose service groups (`dkr-run-selective-compose-service-groups`)

1. Start the lab:

   ```bash
   tld start dkr-run-selective-compose-service-groups
   ```

2. `$HOME/ce-labs/sel-prof/compose.yaml` defines `core` (no profile), `admin-ui` (`profiles: ["admin"]`), and `seed-job` (`profiles: ["tools"]`).
3. Start only `core` and `admin-ui` in detached mode by enabling the `admin` profile, leaving `seed-job` unstarted.
4. Validate your solution:

   ```bash
   tld check
   ```

