## Compose Configuration Reuse and Extensions

Large Compose projects avoid copy-pasting identical service settings using three complementary mechanisms: **YAML anchors (`x-*`)**, **`extends:`**, and **`include:`**.

---

## 1. YAML Anchors & `x-*` Extension Fields (Single-File Reuse)

YAML anchors (`&name`) and merge keys (`<<: *name`) work **within a single file**—usually paired with a top-level `x-*` extension field that Compose ignores during validation:

```yaml
x-common-worker: &common-worker
  image: alpine:3.18.5
  restart: unless-stopped
  command: ["sleep", "1000"]

services:
  worker-a:
    <<: *common-worker
  worker-b:
    <<: *common-worker
```

---

## 2. Compose `extends:` (Cross-File Service Inheritance)

Unlike YAML anchors, **`extends:`** is a Compose-level feature that inherits a service definition from **another** file (`common.yaml`) and merges additional keys using Compose's merge rules:

```yaml
services:
  app:
    extends:
      file: common.yaml
      service: base-service
    labels:
      app: billing
```

---

## 3. Modularizing with `include:`

The Compose Specification also supports top-level `include:` to compose separate sub-files into a unified project.

---

## Lab Tasks

### Task 1: Reuse Compose configuration with YAML anchors (`dkr-reuse-compose-configuration-with-yaml-anchors`)

1. Start the lab:

   ```bash
   tld start dkr-reuse-compose-configuration-with-yaml-anchors
   ```

2. In `$HOME/cmp-labs/anchors/compose.yaml`, define `x-common-worker: &common-worker` with `image: alpine:3.18.5`, `restart: unless-stopped`, and `command: ["sleep", "1000"]`.
3. Define services `worker-a` and `worker-b` reusing `&common-worker` via `<<: *common-worker`, and validate the Compose configuration quietly.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Extend Compose service definitions (`dkr-extend-compose-service-definitions`)

1. Start the lab:

   ```bash
   tld start dkr-extend-compose-service-definitions
   ```

2. `$HOME/cmp-labs/extends/common.yaml` defines `base-service`.
3. Create `$HOME/cmp-labs/extends/compose.yaml` defining service `app` that uses `extends:` (`file: common.yaml`, `service: base-service`) and adds `labels: {app: billing}`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Organize reusable Compose fragments (`dkr-organize-reusable-compose-fragments`)

1. Start the lab:

   ```bash
   tld start dkr-organize-reusable-compose-fragments
   ```

2. `$HOME/cmp-labs/fragments/base.yaml` defines `base-svc`.
3. Create `$HOME/cmp-labs/fragments/compose.yaml` defining `svc-1` and `svc-2` (using `extends:` from `base.yaml` or `include:` + `x-*` anchors), then render the resolved configuration in JSON format to `$HOME/cmp-labs/fragments_rendered.json`.
4. Validate your solution:

   ```bash
   tld check
   ```

