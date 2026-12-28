## Compose Configuration Maintenance

Maintaining long-lived Compose repositories means migrating legacy `docker-compose.yml` (`version: "3.x"`) files to the modern Compose Specification (`compose.yaml` without `version:`), removing duplication, and avoiding filename conflicts.

---

## 1. Migrating Legacy `docker-compose.yml` Files

1. Rename `docker-compose.yml` to `compose.yaml`.
2. Remove the obsolete `version:` line (Compose Specification infers the schema automatically).
3. Add an explicit top-level `name:` where appropriate.
4. Validate with `docker compose config --quiet`.

---

## 2. Avoiding Multiple-File Ambiguity

If **both** `compose.yaml` and `docker-compose.yml` exist in the same directory without `-f`, `docker compose` selects `compose.yaml` and emits a warning (`Found multiple config files with supported names`). Remove legacy duplicates after migrating.

---

## Lab Tasks

### Task 1: Migrate legacy Compose file format (`dkr-migrate-legacy-compose-file-format`)

1. Start the lab:

   ```bash
   tld start dkr-migrate-legacy-compose-file-format
   ```

2. `$HOME/cmp-labs/migrate/docker-compose.yml` uses legacy `version: "3.8"`.
3. Migrate it to `$HOME/cmp-labs/migrate/compose.yaml` (removing `docker-compose.yml` and the `version:` field), add top-level `name: migrated-app`, and verify the migrated file passes Compose configuration validation quietly.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Clean up Compose configuration structure (`dkr-clean-up-compose-configuration-structure`)

1. Start the lab:

   ```bash
   tld start dkr-clean-up-compose-configuration-structure
   ```

2. `$HOME/cmp-labs/cleanup/compose.yaml` has an obsolete `version: "3"` field and duplicated `image`, `restart`, and `command` fields across `svc-a` and `svc-b`.
3. Remove `version:`, extract the shared settings into an `x-service-defaults: &service-defaults` anchor block, reuse it in `svc-a` and `svc-b`, and confirm quiet configuration validation passes.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate Compose file compatibility (`dkr-investigate-compose-file-compatibility`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-file-compatibility
   ```

2. `$HOME/cmp-labs/compat/` contains both `compose.yaml` and `docker-compose.yml`.
3. Render the resolved configuration from `$HOME/cmp-labs/compat` to observe which file Compose prioritizes and whether `version:` is required.
4. Record your findings in `$HOME/cmp-labs/compat_report.txt`:
   ```text
   preferred_file=<filename>
   version_field_required=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

