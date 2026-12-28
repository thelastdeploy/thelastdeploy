# Memory and Swap Management

Memory limits protect the host from a single container exhausting physical RAM and triggering the host kernel's OOM killer against critical system daemons.

---

## Memory, Swap, and Reservation Flags

| Flag | Meaning | Example |
| :--- | :--- | :--- |
| `--memory` (`-m`) | Hard RAM limit | `--memory=64m` |
| `--memory-swap` | **Total** memory + swap (`>= --memory`) | `--memory=64m --memory-swap=128m` (64m RAM + 64m swap) |
| `--memory-swap` equal to `-m` | Disables swap for the container | `--memory=64m --memory-swap=64m` |
| `--memory-reservation` | Soft limit enforced during memory contention | `--memory=128m --memory-reservation=64m` |

> [!IMPORTANT]
> `--memory-swap` specifies the **combined** RAM + swap ceiling, not swap alone. Setting `--memory=64m --memory-swap=64m` gives the container **0 MB** of swap.

---

## Investigating OOM Events (`OOMKilled` and Exit Code `137`)

When a container exceeds its hard memory limit (`--memory`), the kernel cgroup OOM killer terminates the offending process with `SIGKILL` (`ExitCode: 137`) and Docker records `State.OOMKilled: true`:

```bash
docker inspect --format 'oom={{.State.OOMKilled}} exit={{.State.ExitCode}}' my-container
```

---

## Lab Tasks

### Task 1: Configure Container Memory Limit (`dkr-configure-container-memory-limit`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-memory-limit
   ```
2. Launch `res-mem-limit` from `alpine:3.18.5` with `--memory=64m` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Container Memory and Swap Limits (`dkr-configure-container-memory-and-swap-limits`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-memory-and-swap-limits
   ```
2. Launch `res-mem-swap` from `alpine:3.18.5` with `--memory=64m` and `--memory-swap=128m` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure Container Memory Reservation (`dkr-configure-container-memory-reservation`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-memory-reservation
   ```
2. Launch `res-mem-reserve` from `alpine:3.18.5` with `--memory=128m` and `--memory-reservation=64m` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Investigate Container Out-of-Memory Events (`dkr-investigate-container-out-of-memory-events`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-container-out-of-memory-events
   ```
2. Inspect `res-oom-sample` using `docker inspect` to confirm its `State.OOMKilled` and `State.ExitCode`, and write the findings to `$HOME/res-labs/oom/oom-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

