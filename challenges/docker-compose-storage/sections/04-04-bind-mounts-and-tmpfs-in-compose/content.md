## Bind Mounts and Tmpfs in Compose

Compose supports **bind mounts** (relative or absolute host paths) and **`tmpfs` mounts** (in-memory ephemeral storage) using the same `volumes:` block—preferring long syntax for clarity and advanced options.

---

## 1. Long-Syntax Bind Mounts and Read-Only Protection

```yaml
services:
  app:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    volumes:
      - type: bind
        source: ./config
        target: /etc/app
        read_only: true
```

---

## 2. `tmpfs` Mounts in Compose

```yaml
services:
  app:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    volumes:
      - type: tmpfs
        target: /tmp/ram
        tmpfs:
          size: 33554432
```

---

## Lab Tasks

### Task 1: Configure Compose bind mount long syntax (`dkr-configure-compose-bind-mount-long-syntax`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-bind-mount-long-syntax
   ```

2. `$HOME/cs-labs/bind/config/app.conf` exists on the host.
3. In `$HOME/cs-labs/bind/compose.yaml`, set `name: cs-bind` and configure service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) using **long syntax** (`type: bind`, `source: ./config`, `target: /etc/app`), then start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure Compose tmpfs mount (`dkr-configure-compose-tmpfs-mount`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-tmpfs-mount
   ```

2. In `$HOME/cs-labs/tmpfs/compose.yaml`, set `name: cs-tmpfs` and configure service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) with a `tmpfs` mount at `/tmp/ram` sized to `33554432` bytes (32 MiB).
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure read-only Compose mounts (`dkr-configure-read-only-compose-mounts`)

1. Start the lab:

   ```bash
   tld start dkr-configure-read-only-compose-mounts
   ```

2. `$HOME/cs-labs/ro/html/index.html` exists on the host.
3. In `$HOME/cs-labs/ro/compose.yaml`, set `name: cs-ro` and mount `./html` at `/usr/share/nginx/html` **read-only** (`read_only: true`) on service `web` (`nginx:alpine`), then start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

