# User Namespace Remapping

**User namespace remapping (`userns-remap`)** keeps `dockerd` running as `root` while isolating every container inside a dedicated Linux user namespace mapped to subordinate host IDs.

---

## Subordinate ID Ranges (`/etc/subuid` and `/etc/subgid`)

Before enabling `userns-remap`, the host must allocate non-overlapping subordinate UID/GID ranges for the remap user (commonly `dockremap`):

```text
# /etc/subuid
dockremap:100000:65536

# /etc/subgid
dockremap:100000:65536
```

Each line grants 65,536 contiguous IDs starting at `100000`.

---

## Configuring `userns-remap` in `daemon.json`

In `/etc/docker/daemon.json`, set `"userns-remap"` to the target username (or `"default"` to let Docker manage `dockremap`):

```json
{
  "userns-remap": "dockremap"
}
```

When active, `docker info --format '{{.SecurityOptions}}'` includes `name=userns`.

> [!NOTE]
> Changing `userns-remap` on a live daemon switches Docker's image/volume storage root to `/var/lib/docker/<uid>.<gid>/` so existing unremapped images and volumes are separated from remapped ones.

---

## Lab Tasks

### Task 1: Inspect User Namespace Configuration (`dkr-inspect-user-namespace-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-user-namespace-configuration
   ```
2. Inspect `/etc/subuid`, `/etc/subgid`, and `docker info` security options, saving the summary to `$HOME/rl-labs/userns-inspect/userns-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure User Namespace Remapping (`dkr-configure-user-namespace-remapping`)

1. Start the lab:
   ```bash
   tld start dkr-configure-user-namespace-remapping
   ```
2. Configure the staged daemon configuration `$HOME/rl-labs/userns-cfg/daemon.json` with `"userns-remap": "dockremap"` and add the matching `dockremap:200000:65536` entry to `$HOME/rl-labs/userns-cfg/subuid`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Container-to-Host UID Mapping (`dkr-investigate-container-host-uid-mapping`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-container-host-uid-mapping
   ```
2. Analyze the captured `uid_map` in `$HOME/rl-labs/uid-map/uid_map.sample` to compute the exact host UID for container `UID 0` and container `UID 1000`, writing the results to `mapped-uids.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Verify Container GID Mapping (`dkr-verify-container-gid-mapping`)

1. Start the lab:
   ```bash
   tld start dkr-verify-container-gid-mapping
   ```
2. Inspect `/proc/self/gid_map` inside a running `alpine:3.18.5` container and verify the staged `gid_map` range in `$HOME/rl-labs/gid-map/gid-check.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

