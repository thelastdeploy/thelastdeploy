## Defining Compose Projects and Services

A **Compose project** groups one or more services, networks, and volumes under a single lifecycle managed by `docker compose up -d` and `docker compose down`.

---

## 1. Writing a `compose.yaml` Service

Each entry under `services:` defines a container template:

```yaml
name: cmp-org-app

services:
  api:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
  proxy:
    image: nginx:alpine
    ports:
      - "8090:80"
```

Start and inspect the project from the directory containing `compose.yaml`:

```bash
docker compose up -d
docker compose ps
```

---

## Lab Tasks

### Task 1: Create first Compose project (`dkr-create-first-compose-project`)

1. Start the lab:

   ```bash
   tld start dkr-create-first-compose-project
   ```

2. In `$HOME/cmp-labs/first/compose.yaml`, define a Compose file (without a `version:` field) with a service named `web` using `image: nginx:alpine` and publishing `8090:80`.
3. Start the project in detached mode and verify that `http://localhost:8090` responds over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Define multiple Compose services (`dkr-define-multiple-compose-services`)

1. Start the lab:

   ```bash
   tld start dkr-define-multiple-compose-services
   ```

2. In `$HOME/cmp-labs/multi/compose.yaml`, define two services:
   - `web` using `nginx:alpine`
   - `worker` using `alpine:3.18.5` with `command: ["sleep", "1000"]`
3. Start both services in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Organize Compose project structure (`dkr-organize-compose-project-structure`)

1. Start the lab:

   ```bash
   tld start dkr-organize-compose-project-structure
   ```

2. In `$HOME/cmp-labs/org/compose.yaml`, set top-level `name: cmp-org-app` and define two services: `api` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) and `proxy` (`nginx:alpine`).
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

