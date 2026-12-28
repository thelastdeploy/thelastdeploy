## Container Logs and Log Management

Containerized applications write logs to **stdout** and **stderr**, which `dockerd` captures via its logging driver (typically `json-file`) and exposes through `docker logs`.

---

## 1. Separating `stdout` and `stderr`

`docker logs` forwards container `stdout` to your terminal's `stdout`, and container `stderr` to your terminal's `stderr`—so standard shell redirection separates them cleanly:

```bash
docker logs my-app > stdout.log 2> stderr.log
```

---

## 2. Filtering Logs with `--tail`, `--since`, and `--timestamps`

- `--tail N`: Show only the last `N` lines.
- `--since 5m` / `--until`: Filter by relative duration or RFC3339 timestamp.
- `-t` / `--timestamps`: Prepend ISO timestamps to every log line.
- `-f` / `--follow`: Stream new log lines live as they are written.

```bash
docker logs -t --tail 20 my-app
docker logs -f --tail 5 my-app
```

---

## Lab Tasks

### Task 1: Read container log streams (`dkr-read-container-log-streams`)

1. Start the lab:

   ```bash
   tld start dkr-read-container-log-streams
   ```

2. Container `insp-streams-app` wrote one line to `stdout` and one line to `stderr`.
3. Redirect `docker logs insp-streams-app` so `stdout` goes to `$HOME/insp-labs/stdout.log` and `stderr` goes to `$HOME/insp-labs/stderr.log`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Filter container logs by time (`dkr-filter-container-logs-by-time`)

1. Start the lab:

   ```bash
   tld start dkr-filter-container-logs-by-time
   ```

2. Container `insp-time-app` logged `early-event`, waited, and then logged `recent-event`.
3. Filter `insp-time-app`'s logs to capture only the recent event into `$HOME/insp-labs/recent.log`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Follow live container logs (`dkr-follow-live-container-logs`)

1. Start the lab:

   ```bash
   tld start dkr-follow-live-container-logs
   ```

2. Container `insp-live-app` is continuously emitting `tick-<n>` log lines every second.
3. Follow its live logs briefly (using a short timeout so the command exits) to capture live output into `$HOME/insp-labs/live.log`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Investigate container log output (`dkr-investigate-container-log-output`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-container-log-output
   ```

2. Container `insp-err-app` emitted multiple `INFO` lines and an `ERROR` line.
3. Inspect `insp-err-app`'s logs with timestamps, extract the `ERROR` line, and save it to `$HOME/insp-labs/error_line.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

