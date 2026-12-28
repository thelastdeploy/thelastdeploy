## Investigating Container Processes

You do not always need to `docker exec` into a container to see what is running inside it or how much CPU and memory it is using. Docker provides `docker top` and `docker stats` directly from the host.

---

## 1. `docker top`

`docker top <container>` lists the running processes inside a container using host PIDs (even if the container image has no `ps` tool installed):

```bash
docker top my-app -eo pid,comm
```

---

## 2. `docker stats`

`docker stats` streams live CPU, memory, network I/O, and block I/O metrics. For scripts and quick snapshots, use `--no-stream`:

```bash
docker stats --no-stream --format '{{.Name}}|{{.MemUsage}}' my-app
```

---

## Lab Tasks

### Task 1: Inspect container processes (`dkr-inspect-container-processes`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-container-processes
   ```

2. Container `insp-proc-app` is running. List its running processes from the host (showing PID and command).
3. Save the output to `$HOME/insp-labs/top_procs.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate container resource usage (`dkr-investigate-container-resource-usage`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-container-resource-usage
   ```

2. Container `insp-stats-app` is running with a `128m` memory limit.
3. Capture a single non-streaming resource usage snapshot for `insp-stats-app` formatted as `<name>|<mem-usage>` and save the output to `$HOME/insp-labs/stats.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

