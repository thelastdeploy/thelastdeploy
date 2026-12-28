## Mount Selection and Troubleshooting

Choosing the right mount type—**volume**, **bind mount**, or **tmpfs**—and knowing how to inspect and fix mount permissions keeps containerized applications reliable and secure.

---

## 1. Choosing the Right Mount Type

| Use Case | Recommended Mount |
| :--- | :--- |
| Persistent database / stateful app data | **Named Volume** |
| Injecting host configs or live dev code | **Bind Mount** (prefer `:ro` for configs) |
| Sensitive tokens or ephemeral RAM scratch | **`tmpfs` Mount** |

A single container can combine all three mount types at once.

---

## 2. Inspecting Mount Configuration

`docker inspect` shows volumes and bind mounts under `.Mounts` and `tmpfs` mounts under `.HostConfig.Tmpfs` or `.HostConfig.Mounts`:

```bash
docker inspect my-app --format '{{json .Mounts}}' | jq .
docker inspect my-app --format '{{json .HostConfig.Tmpfs}}'
```

---

## 3. Resolving Bind Mount Permission Issues

Unlike named volumes (which Docker initializes), bind mounts expose the **exact host directory permissions and UID/GID ownership** inside the container. If a container runs as UID `1000` and the host directory is `0700` owned by `root:root`, writes fail with `Permission denied` until you update host ownership (`chown 1000:1000 <host-dir>`).

---

## Lab Tasks

### Task 1: Compare volume, bind, and tmpfs mounts (`dkr-compare-volume-bind-and-tmpfs-mounts`)

1. Start the lab:

   ```bash
   tld start dkr-compare-volume-bind-and-tmpfs-mounts
   ```

2. Create a named volume `bm-named-vol`. `$HOME/bm-labs/multi-cfg/cfg.txt` already exists on the host.
3. Run a single detached `alpine:3.18.5` container named `bm-multi-mount` (`sleep 1000`) with:
   - Named volume `bm-named-vol` mounted at `/var/lib/data`
   - Bind mount `$HOME/bm-labs/multi-cfg` mounted at `/etc/cfg` **read-only**
   - `tmpfs` mount at `/tmp/scratch`
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Diagnose container mount configuration (`dkr-diagnose-container-mount-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-container-mount-configuration
   ```

2. Container `bm-diag-app` is running with three mounts at `/data`, `/host`, and `/tmp/ephem`.
3. Inspect `bm-diag-app` (`docker inspect`) and record the mount type (`volume`, `bind`, or `tmpfs`) for each destination in `$HOME/bm-labs/diag_mounts.txt`:
   ```text
   data=<type>
   host=<type>
   ephem=<type>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Resolve bind mount permission issues (`dkr-resolve-bind-mount-permission-issues`)

1. Start the lab:

   ```bash
   tld start dkr-resolve-bind-mount-permission-issues
   ```

2. Container `bm-perm-app` runs as UID `1000:1000` with `$HOME/bm-labs/perm-host` bind-mounted at `/app/out`. Currently `$HOME/bm-labs/perm-host` is owned by `root:root` (`0700`).
3. Fix the ownership of `$HOME/bm-labs/perm-host` on the host so UID `1000` can write to it, then write `bind-ok` to `/app/out/result.txt` from inside `bm-perm-app`.
4. Validate your solution:

   ```bash
   tld check
   ```

