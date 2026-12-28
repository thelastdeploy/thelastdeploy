## Stateful Service Storage Workflows

Operating stateful services in Compose—databases, queues, and search indexes—requires reliable patterns for container recreation, volume backups, and migrating data between volumes.

---

## 1. Recreating Stateful Services Safely

Using `docker compose up -d --force-recreate` replaces the container while keeping its named volume intact.

---

## 2. Backing Up, Restoring, and Migrating Compose Volumes

You can back up, restore, or migrate Compose volumes using a short-lived `alpine:3.18.5` container:

```bash
# Backup cs-bkp_src-data to host archive
docker run --rm -v cs-bkp_src-data:/data:ro -v "$HOME/cs-labs:/backup" \
  alpine:3.18.5 tar -czf /backup/compose_backup.tar.gz -C /data .

# Migrate directly between two volumes
docker run --rm -v cs-mig-old:/from:ro -v cs-mig-new:/to \
  alpine:3.18.5 sh -c 'cp -a /from/. /to/'
```

---

## Lab Tasks

### Task 1: Configure Compose database persistence (`dkr-configure-compose-database-persistence`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-database-persistence
   ```

2. In `$HOME/cs-labs/db/compose.yaml`, set `name: cs-db`, declare named volume `pg-data`, and mount it at `/var/lib/postgresql/data` on service `db` (`alpine:3.18.5`, `command: ["sleep", "1000"]`).
3. Start the project in detached mode, write `schema_v1` to `/var/lib/postgresql/data/version.txt` inside `db`, force-recreate the `db` container, and confirm `version.txt` persists.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Backup and restore Compose volume data (`dkr-backup-and-restore-compose-volume-data`)

1. Start the lab:

   ```bash
   tld start dkr-backup-and-restore-compose-volume-data
   ```

2. Project `cs-bkp` has volume `cs-bkp_src-data` containing `/data/records.csv`.
3. Back up `cs-bkp_src-data` into `$HOME/cs-labs/compose_backup.tar.gz`.
4. Create a new volume `cs-restored-vol` and restore `$HOME/cs-labs/compose_backup.tar.gz` into `cs-restored-vol`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Migrate data between Compose volumes (`dkr-migrate-data-between-compose-volumes`)

1. Start the lab:

   ```bash
   tld start dkr-migrate-data-between-compose-volumes
   ```

2. Volume `cs-mig-old` contains `/data/ledger.dat` (`tx-100`).
3. Create volume `cs-mig-new`, copy all data from `cs-mig-old` to `cs-mig-new`, update `$HOME/cs-labs/migrate/compose.yaml` (`name: cs-mig`) so service `app` mounts external `cs-mig-new` at `/data`, and start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

