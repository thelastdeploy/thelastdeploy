# Logging Driver Troubleshooting

When `docker logs <container>` returns nothing or fails with an error, the cause is almost always one of three issues:

1. **Application writes to a file inside the container instead of `stdout`/`stderr`:** Docker's logging drivers only capture `PID 1`'s `stdout` and `stderr` streams.
2. **Logging is disabled (`--log-driver=none`) or dual-logging cache is disabled (`cache-disabled=true`):** `docker logs` cannot read from `none`, or from remote drivers when local caching is turned off.
3. **Log rotation or truncation removed older entries:** A small `max-size` with `max-file=1` overwrote earlier startup logs.

---

## Lab Tasks

### Task 1: Troubleshoot Missing Container Logs (`dkr-troubleshoot-missing-container-logs`)

1. Start the lab:
   ```bash
   tld start dkr-troubleshoot-missing-container-logs
   ```
2. Diagnose why `docker logs log-missing-app` is empty (the process writes to `/var/log/app.log` instead of `stdout`), recreate it writing to `stdout`, and verify `docker logs log-missing-app` shows `app-log-restored`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Investigate Docker Logs Driver Limitations (`dkr-investigate-docker-logs-driver-limitations`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-docker-logs-driver-limitations
   ```
2. Test `docker logs` on `log-lim-none` (`--log-driver=none`) and `log-lim-nocache` (`syslog` with `cache-disabled=true`) and record which driver/option blocks `docker logs` in `$HOME/log-labs/lim/limitations.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Restore Container Log Access (`dkr-restore-container-log-access`)

1. Start the lab:
   ```bash
   tld start dkr-restore-container-log-access
   ```
2. Recreate `log-restore-app` (currently running with `--log-driver=none`) using `--log-driver=local` so `docker logs log-restore-app` returns `restored-access-ok`.
3. Validate your solution:
   ```bash
   tld check
   ```

