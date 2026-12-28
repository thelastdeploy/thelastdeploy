# Production Operations and Maintenance

Operating Compose in production requires routine status checks, targeted recovery when a single service degrades, safe cleanup of stale containers without touching persistent volumes, and automated pre-flight validation.

---

## Inspecting Stack Status and Health

```bash
# Machine-readable or formatted status of all services including health
docker compose ps -a --format "table {{.Service}}\t{{.State}}\t{{.Status}}"

# Inspect recent logs for a failing service
docker compose logs --tail=50 worker
```

---

## Safe Resource Cleanup (`--remove-orphans` without `-v`)

When a service is renamed or removed from `compose.yaml`, the old container becomes an **orphan**:

- `docker compose up -d --remove-orphans` removes orphaned containers cleanly while keeping running services and named volumes intact.
- **Warning:** Never pass `-v` (`docker compose down -v`) in production maintenance unless you intentionally want to destroy persistent database volumes.

---

## Lab Tasks

### Task 1: Inspect Production Compose Stack Status (`dkr-inspect-production-compose-stack-status`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-production-compose-stack-status
   ```
2. Inspect the running stack at `$HOME/cpd-labs/inspect-stack` and write the status report (`docker compose ps -a`) to `$HOME/cpd-labs/inspect-stack/status-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Recreate Failed Production Service (`dkr-recreate-failed-production-service`)

1. Start the lab:
   ```bash
   tld start dkr-recreate-failed-production-service
   ```
2. Diagnose why `worker` in `$HOME/cpd-labs/failed-svc` is exiting, fix the command/configuration in `compose.yaml`, and recreate `worker` so the stack is healthy.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Manage Production Compose Resource Cleanup (`dkr-manage-production-compose-resource-cleanup`)

1. Start the lab:
   ```bash
   tld start dkr-manage-production-compose-resource-cleanup
   ```
2. Remove the orphaned `legacy-worker` container in `$HOME/cpd-labs/cleanup-prod` using `docker compose up -d --remove-orphans` while preserving the `db_data` volume and its data.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Validate Production Deployment Readiness (`dkr-validate-production-deployment-readiness`)

1. Start the lab:
   ```bash
   tld start dkr-validate-production-deployment-readiness
   ```
2. Run `docker compose -f compose.yaml -f compose.prod.yaml config -q` in `$HOME/cpd-labs/readiness`, fix the validation error in `compose.prod.yaml`, and save `READY` to `readiness.txt` after `config -q` succeeds.
3. Validate your solution:
   ```bash
   tld check
   ```

