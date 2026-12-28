## Volume Naming and Lifecycle

By default, Compose prefixes every managed volume with `<project>_` and labels it with `com.docker.compose.project=<project>`. You can override this with `name:` or attach a pre-existing volume with `external: true`.

---

## 1. Project-Scoped vs. Explicit vs. External Volumes

```yaml
volumes:
  # Default: creates <project>_cache-vol (deleted by `down -v`)
  cache-vol:

  # Explicit name: creates custom-app-storage (still managed by Compose, deleted by `down -v`)
  data:
    name: custom-app-storage

  # External: uses pre-existing ext-shared-vol (NEVER deleted by `down -v`)
  ext-shared-vol:
    external: true
```

---

## Lab Tasks

### Task 1: Inspect Compose volume project scoping (`dkr-inspect-compose-volume-project-scoping`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-compose-volume-project-scoping
   ```

2. Project `cs-scope` has created a managed volume `cache-vol`.
3. Inspect the volume `cs-scope_cache-vol` and record its full Docker volume name and `com.docker.compose.project` label in `$HOME/cs-labs/scope_vol.txt`:
   ```text
   volume_name=<volume-name>
   project_label=<project-name>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure explicit Compose volume name (`dkr-configure-explicit-compose-volume-name`)

1. Start the lab:

   ```bash
   tld start dkr-configure-explicit-compose-volume-name
   ```

2. In `$HOME/cs-labs/explicit/compose.yaml`, set `name: cs-explicit`, declare top-level volume `data` with explicit `name: custom-app-storage`, and mount `data` at `/data` in service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`).
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Use external Compose volume (`dkr-use-external-compose-volume`)

1. Start the lab:

   ```bash
   tld start dkr-use-external-compose-volume
   ```

2. Pre-existing volume `ext-shared-vol` contains `/data/seed.txt`.
3. In `$HOME/cs-labs/ext/compose.yaml`, set `name: cs-ext`, declare `ext-shared-vol` with `external: true`, and mount it at `/data` in service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`).
4. Start the project in detached mode.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Investigate Compose volume lifecycle (`dkr-investigate-compose-volume-lifecycle`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-volume-lifecycle
   ```

2. Project `cs-life` (`$HOME/cs-labs/life/compose.yaml`) uses both a managed volume (`tmp-vol`) and an external volume (`cs-life-ext-keep`).
3. From `$HOME/cs-labs/life`, tear down the project without removing volumes and check which volumes remain; then bring the project back up and tear it down with volume removal to observe which volumes are deleted.
4. Record the lifecycle behavior in `$HOME/cs-labs/lifecycle.txt`:
   ```text
   down_removes_managed=<yes|no>
   down_v_removes_managed=<yes|no>
   down_v_removes_external=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

