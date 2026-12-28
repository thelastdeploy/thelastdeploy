# Process and PID Resource Controls

CPU and memory limits alone do **not** stop a fork bomb. A container spawning thousands of tiny idle processes can exhaust the host's kernel PID table (`kernel.pid_max`) while using very little RAM or CPU.

---

## Limiting Container Processes (`--pids-limit`)

`--pids-limit=<N>` configures the Linux cgroup `pids.max` controller for the container:

```bash
docker run -d --name worker --pids-limit=32 alpine:3.18.5 sleep infinity
```

Once a container reaches `pids.max` active tasks/threads, any further `fork()`/`clone()` call fails immediately inside the container with `Resource temporarily unavailable` (`EAGAIN`)—leaving the host untouched.

---

## Inspecting Container Process Counts

- `docker top <container>` lists processes running inside the container.
- `docker stats --no-stream --format '{{.Name}} pids={{.PIDs}}' <container>` reports the current cgroup PID count.

---

## Lab Tasks

### Task 1: Configure Container PID Limit (`dkr-configure-container-pid-limit`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-pid-limit
   ```
2. Launch `res-pid-limit` from `alpine:3.18.5` with `--pids-limit=32` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect Container Process Consumption (`dkr-inspect-container-process-consumption`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-process-consumption
   ```
2. Inspect running processes in `res-proc-watch` using `docker top` and `docker stats --no-stream`, saving the `PIDs` count to `$HOME/res-labs/pid-watch/pids.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Process Exhaustion in Container (`dkr-investigate-process-exhaustion-in-container`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-process-exhaustion-in-container
   ```
2. Run a tightly bounded test inside `res-pid-capped` (`--pids-limit=10`) that attempts to spawn 15 background `sleep 2` processes, capturing the `Resource temporarily unavailable` / `can't fork` error into `$HOME/res-labs/pid-exhaust/fork-error.log`.
3. Validate your solution:
   ```bash
   tld check
   ```

