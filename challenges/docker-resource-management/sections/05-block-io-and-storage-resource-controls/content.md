# Block I/O and Storage Resource Controls

Heavy disk reads or writes from one container can saturate shared storage bandwidth. Docker provides **Block I/O (blkio)** flags to control relative I/O priority and per-device throughput.

---

## Block I/O Weight and Device Throttling

| Flag | Purpose | Range / Format |
| :--- | :--- | :--- |
| `--blkio-weight` | Relative block I/O weight under contention | `10` to `1000` (default `500`) |
| `--device-read-bps` | Cap read throughput on a block device | `--device-read-bps=/dev/sda:10mb` |
| `--device-write-bps` | Cap write throughput on a block device | `--device-write-bps=/dev/sda:10mb` |

```bash
docker run -d --name io-limited \
  --blkio-weight=300 \
  --device-read-bps=/dev/null:1mb \
  alpine:3.18.5 sleep infinity
```

> [!NOTE]
> Kernel support for `--blkio-weight` and `--device-*-bps` depends on the Linux I/O scheduler (BFQ/CFQ on cgroup v1, or the `io` controller on cgroup v2) and the underlying storage driver. On some cloud VMs or nested container runtimes, `dockerd` may warn or reject blkio flags when the `io` cgroup controller is unavailable.

---

## Inspecting Block I/O Statistics

Use `docker stats --no-stream --format '{{.Name}} io={{.BlockIO}}'` to view cumulative bytes read/written per container.

---

## Lab Tasks

### Task 1: Configure Container Block I/O Weight (`dkr-configure-container-block-io-weight`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-block-io-weight
   ```
2. Check whether the `io`/`blkio` cgroup controller is supported and launch `res-blkio-weight` with `--blkio-weight=300` (or record the unsupported kernel message in `$HOME/res-labs/blkio-weight/status.txt` if the runtime rejects blkio).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Container Device Read/Write Limits (`dkr-configure-container-device-read-write-limits`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-device-read-write-limits
   ```
2. Launch `res-blkio-bps` with `--device-read-bps` and `--device-write-bps` on the primary block device (or `/dev/null` if no block device is exposed, or record unsupported cgroup status).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect Container Block I/O Statistics (`dkr-inspect-container-block-io-statistics`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-block-io-statistics
   ```
2. Run a bounded 2 MB write inside `res-io-watch` and capture `docker stats --no-stream --format '{{.Name}} {{.BlockIO}}' res-io-watch` to `$HOME/res-labs/blkio-stats/io-stats.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

