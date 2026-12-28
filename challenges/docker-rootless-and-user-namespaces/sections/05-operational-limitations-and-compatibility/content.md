# Operational Limitations and Compatibility

While Rootless Docker significantly shrinks the host-root attack surface, it introduces well-known operational constraints you must evaluate before adopting it:

---

## Known Rootless Docker Limitations

1. **Cgroups:** Resource limits (`--memory`, `--cpus`, `--pids-limit`) require **cgroup v2** with systemd delegation; on cgroup v1, most resource limits are ignored in rootless mode.
2. **Privileged ports:** Binding ports `< 1024` fails unless `ip_unprivileged_port_start=0` or `CAP_NET_BIND_SERVICE` is set on `rootlesskit`.
3. **Storage drivers:** Only `overlay2` (on modern kernels >= 5.11) and `fuse-overlayfs` / `vfs` are supported; `devicemapper` and `btrfs` quota features are unavailable.
4. **`--network=host` and `--ip`:** `--network=host` attaches to `rootlesskit`'s network namespace, not the host's root network namespace.
5. **AppArmor:** Rootless Docker does not support AppArmor profiles out of the box on most distributions.

---

## Diagnosing UID-Mapped Permission Failures

When a rootless or `--user`-mapped container mounts a host directory owned by `root:root` (`0700`), the container process fails with `Permission denied`—even if the process appears to be `root` inside its own user namespace. Fixing it requires aligning host ownership (`chown`) or permissions with the mapped UID/GID.

---

## Lab Tasks

### Task 1: Identify Rootless Docker Limitations (`dkr-identify-rootless-docker-limitations`)

1. Start the lab:
   ```bash
   tld start dkr-identify-rootless-docker-limitations
   ```
2. Check whether the system uses cgroup v2 (`/sys/fs/cgroup/cgroup.controllers`) and record the cgroup version + rootless compatibility note in `$HOME/rl-labs/limits/cgroup-check.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Compare Rootless and Rootful Docker (`dkr-compare-rootless-and-rootful-docker`)

1. Start the lab:
   ```bash
   tld start dkr-compare-rootless-and-rootful-docker
   ```
2. Review the two daemon profiles in `$HOME/rl-labs/compare-modes/profiles.json` and classify which profile protects against daemon compromise vs. container escape only in `comparison-result.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Diagnose Rootless Container Permission Issues (`dkr-diagnose-rootless-container-permission-issues`)

1. Start the lab:
   ```bash
   tld start dkr-diagnose-rootless-container-permission-issues
   ```
2. Diagnose why `rl-perm-app` (`--user 1000:1000`) fails to write to `$HOME/rl-labs/perm-issue/shared` (owned by `0:0` mode `0700`), fix the host directory ownership to `1000:1000`, and verify the container writes `perm-fixed-ok`.
3. Validate your solution:
   ```bash
   tld check
   ```

