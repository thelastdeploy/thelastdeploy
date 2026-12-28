## Source Code Mounting and Live Reload

Fast inner-loop development requires seeing code changes inside the container immediately without rebuilding the image on every save.

---

## 1. Bind-Mounting Source Directories

```yaml
services:
  web:
    image: nginx:alpine
    ports:
      - "8097:80"
    volumes:
      - ./src:/usr/share/nginx/html
```

---

## 2. Configuring `develop.watch`

Compose's `develop.watch` block declares automatic synchronization rules:

```yaml
services:
  web:
    image: nginx:alpine
    develop:
      watch:
        - action: sync
          path: ./html
          target: /usr/share/nginx/html
          ignore:
            - "*.tmp"
```

Common actions: `sync` (copy changed files), `sync+restart` (copy and restart container), and `rebuild` (rebuild image when dependency manifests change).

---

## Lab Tasks

### Task 1: Mount application source into Compose (`dkr-mount-application-source-into-compose`)

1. Start the lab:

   ```bash
   tld start dkr-mount-application-source-into-compose
   ```

2. `$HOME/cdw-labs/src-mount/src/index.html` contains `<h1>v1</h1>`.
3. In `$HOME/cdw-labs/src-mount/compose.yaml`, set `name: cdw-src`, define `web` (`nginx:alpine`, `ports: ["8097:80"]`) bind-mounting `./src` to `/usr/share/nginx/html`, and start the project in detached mode.
4. Update `$HOME/cdw-labs/src-mount/src/index.html` to `<h1>v2</h1>` and verify `http://localhost:8097` serves `<h1>v2</h1>`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure development file watch (`dkr-configure-development-file-watch`)

1. Start the lab:

   ```bash
   tld start dkr-configure-development-file-watch
   ```

2. In `$HOME/cdw-labs/watch/compose.yaml`, set `name: cdw-watch` and define service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) with a `develop.watch` rule using `action: sync+restart`, `path: ./src`, and `target: /app/src`.
3. Validate the Compose configuration quietly.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure Compose watch sync action (`dkr-configure-compose-watch-sync-action`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-watch-sync-action
   ```

2. In `$HOME/cdw-labs/watch-sync/compose.yaml`, set `name: cdw-watch-sync` and define service `web` (`nginx:alpine`) with `develop.watch` using `action: sync`, `path: ./html`, `target: /usr/share/nginx/html`, and `ignore: ["*.tmp"]`.
3. Validate the Compose configuration quietly.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Test application live reload (`dkr-test-application-live-reload`)

1. Start the lab:

   ```bash
   tld start dkr-test-application-live-reload
   ```

2. `$HOME/cdw-labs/reload/` has `compose.yaml` (`name: cdw-reload`, `web` on `8098:80`) and `src/index.html` (`reload-v1`).
3. Start the project in detached mode, update `src/index.html` to `reload-v2`, and save the HTTP response from `http://localhost:8098` to `$HOME/cdw-labs/reload_out.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

