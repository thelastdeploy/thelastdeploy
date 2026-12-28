## Development-Specific Configuration

Instead of modifying `compose.yaml` for local debugging, place development-only environment variables, watcher commands, and loopback debug ports in `compose.override.yaml` or `compose.dev.yaml`.

---

## 1. Automatic Development Overrides (`compose.override.yaml`)

When you run `docker compose up -d` without `-f`, Compose automatically merges `compose.override.yaml` on top of `compose.yaml`:

```yaml
# compose.override.yaml
services:
  api:
    environment:
      APP_ENV: development
      DEBUG: "true"
    ports:
      - "127.0.0.1:9229:9229"
```

Binding debug ports to `127.0.0.1` ensures debuggers are only reachable from your local workstation.

---

## Lab Tasks

### Task 1: Create Compose development override (`dkr-create-compose-development-override`)

1. Start the lab:

   ```bash
   tld start dkr-create-compose-development-override
   ```

2. `$HOME/cdw-labs/override/compose.yaml` (`name: cdw-ovr`) sets `APP_ENV: production`.
3. Create `$HOME/cdw-labs/override/compose.override.yaml` overriding `APP_ENV: development` and adding `DEBUG: "true"` on `api`, then start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Override development service commands (`dkr-override-development-service-commands`)

1. Start the lab:

   ```bash
   tld start dkr-override-development-service-commands
   ```

2. `$HOME/cdw-labs/cmd-ovr/compose.yaml` (`name: cdw-cmd`) runs `app` in `prod-mode`.
3. Create `$HOME/cdw-labs/cmd-ovr/compose.dev.yaml` overriding `app`'s `command:` to `["sh", "-c", "echo dev-watch-mode > /tmp/mode && sleep 1000"]`, and start the project in detached mode using both `compose.yaml` and `compose.dev.yaml`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure development debug ports (`dkr-configure-development-debug-ports`)

1. Start the lab:

   ```bash
   tld start dkr-configure-development-debug-ports
   ```

2. `$HOME/cdw-labs/dbg-port/compose.yaml` (`name: cdw-dbg`) runs `app` listening on port `9229` without publishing it.
3. Create `$HOME/cdw-labs/dbg-port/compose.override.yaml` publishing `127.0.0.1:9229:9229` on `app`, then start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

