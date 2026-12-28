# CPU Resource Management

Docker offers three complementary ways to govern container CPU usage: **hard quotas** (`--cpus`), **relative contention weights** (`--cpu-shares`), and **CPU core pinning** (`--cpuset-cpus`).

---

## Hard CPU Quota (`--cpus`)

`--cpus=<value>` caps how much total CPU time a container can consume per 100 ms scheduling period:

```bash
# Limit container to 50% of one CPU core (NanoCpus = 500000000)
docker run -d --name api --cpus=0.5 alpine:3.18.5 sleep infinity
```

In `docker inspect`, `--cpus` is stored in `HostConfig.NanoCpus` (in billionths of a CPU: `1.5` CPUs = `1500000000`).

---

## Relative CPU Shares (`--cpu-shares`)

`--cpu-shares` defaults to `1024` and only matters when CPU is **contended** across multiple containers:

- Container A with `--cpu-shares=1024` and Container B with `--cpu-shares=512` receive a `2:1` split when both demand 100% CPU.
- If Container A is idle, Container B can use 100% of available CPU.

---

## CPU Affinity (`--cpuset-cpus`)

Pin a container exclusively to specific logical CPU cores (zero-indexed):

```bash
docker run -d --name pinned --cpuset-cpus="0" alpine:3.18.5 sleep infinity
```

---

## Lab Tasks

### Task 1: Configure Container CPU Limit (`dkr-configure-container-cpu-limit`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-cpu-limit
   ```
2. Launch a container named `res-cpu-limit` from `alpine:3.18.5` with `--cpus=0.5` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure CPU Shares and Weight (`dkr-configure-cpu-shares-and-weight`)

1. Start the lab:
   ```bash
   tld start dkr-configure-cpu-shares-and-weight
   ```
2. Launch `res-cpu-high` (`--cpu-shares=2048`) and `res-cpu-low` (`--cpu-shares=512`) from `alpine:3.18.5` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Pin Container to Specific CPUs (`dkr-pin-container-to-specific-cpus`)

1. Start the lab:
   ```bash
   tld start dkr-pin-container-to-specific-cpus
   ```
2. Launch `res-cpu-pinned` from `alpine:3.18.5` pinned to CPU core `0` (`--cpuset-cpus=0`, `sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Inspect Container CPU Consumption (`dkr-inspect-container-cpu-consumption`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-cpu-consumption
   ```
2. Capture a single-shot `docker stats --no-stream` snapshot of `res-cpu-watch` into `$HOME/res-labs/cpu-stats/cpu-usage.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

