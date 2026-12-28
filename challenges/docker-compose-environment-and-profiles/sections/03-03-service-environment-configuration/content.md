## Service Environment Configuration

While `.env` supplies variables for Compose **interpolation**, a service's `environment:` and `env_file:` fields control what environment variables actually exist **inside the running container**.

---

## 1. Explicit `environment:` vs. Host Pass-Through

```yaml
services:
  app:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    environment:
      LOG_LEVEL: info
      PORT: "8080"
      # Pass-through: inherits value from host shell (or .env) without hardcoding
      HOST_TOKEN:
```

---

## 2. Service `env_file:` vs. `environment:` Precedence

`env_file: [runtime.env]` loads all `KEY=VALUE` pairs directly into the container's runtime environment. If the same key appears in both `env_file:` and `environment:`, **`environment:` takes precedence**.

---

## Lab Tasks

### Task 1: Configure service environment variables (`dkr-configure-service-environment-variables`)

1. Start the lab:

   ```bash
   tld start dkr-configure-service-environment-variables
   ```

2. In `$HOME/ce-labs/svc-env/compose.yaml`, define `name: ce-svc-env` and service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) with `environment:` setting `LOG_LEVEL=info` and `PORT=8080`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Pass host environment variables to service (`dkr-pass-host-environment-variables-to-service`)

1. Start the lab:

   ```bash
   tld start dkr-pass-host-environment-variables-to-service
   ```

2. In `$HOME/ce-labs/passthrough/compose.yaml`, define `name: ce-passthrough` and service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) using pass-through syntax `environment: ["HOST_TOKEN"]`.
3. Start the container in detached mode with `HOST_TOKEN=xyz-999` set in your shell.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare env_file and service environment settings (`dkr-compare-env-file-and-service-env-settings`)

1. Start the lab:

   ```bash
   tld start dkr-compare-env-file-and-service-env-settings
   ```

2. `$HOME/ce-labs/cmp-env/` contains `compose.yaml` (using both `env_file: [runtime.env]` and `environment: {SRC: compose_override}`) and `runtime.env` (`SRC=from_env_file`, `DB_NAME=appdb`).
3. Start the project in detached mode, inspect the runtime environment inside `app`, and record the resulting `SRC` and `DB_NAME` values in `$HOME/ce-labs/cmp_env.txt`:
   ```text
   src=<src-value>
   db_name=<db-name>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

