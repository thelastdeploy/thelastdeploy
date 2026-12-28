# Rootless Docker Setup and Configuration

**Rootless Docker** runs both `dockerd` and all container runtimes (`containerd`, `runc`) inside a user namespace owned by a non-root user—with zero `setuid` root daemon processes.

---

## Host Prerequisites

1. **`newuidmap` and `newgidmap`** (from the `uidmap` package) with `subuid`/`subgid` ranges allocated for the user.
2. **Unprivileged user namespaces** enabled in the kernel (`kernel.unprivileged_userns_clone=1` on older Debian kernels, enabled by default on modern kernels).
3. **`dbus-user-session`** and **`systemd --user`** (plus `loginctl enable-linger <user>` so containers survive logout).
4. **Rootless network driver:** `slirp4netns` or `pasta` / `vpnkit` for userspace networking.

---

## Rootless Daemon Paths and User Service

Unlike rootful Docker (`/etc/docker/daemon.json` and `/var/run/docker.sock`), Rootless Docker stores everything under the user's home and XDG runtime directories:

| Resource | Rootful Path | Rootless Path |
| :--- | :--- | :--- |
| **Daemon config** | `/etc/docker/daemon.json` | `~/.config/docker/daemon.json` |
| **Socket** | `/var/run/docker.sock` | `$XDG_RUNTIME_DIR/docker.sock` |
| **Data root** | `/var/lib/docker` | `~/.local/share/docker` |
| **Systemd unit** | `systemctl start docker` | `systemctl --user start docker` |

---

## Lab Tasks

### Task 1: Inspect Rootless Docker Prerequisites (`dkr-inspect-rootless-docker-prerequisites`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-rootless-docker-prerequisites
   ```
2. Check for `newuidmap`, `newgidmap`, `/etc/subuid`, and `/etc/subgid` on the environment and record the prerequisite check in `$HOME/rl-labs/prereqs/prereq-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Rootless Docker Daemon (`dkr-configure-rootless-docker-daemon`)

1. Start the lab:
   ```bash
   tld start dkr-configure-rootless-docker-daemon
   ```
2. Configure the staged rootless daemon config at `$HOME/rl-labs/rootless-cfg/.config/docker/daemon.json` with `"storage-driver": "overlay2"` and `"log-driver": "json-file"`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Manage Rootless Docker User Service (`dkr-manage-rootless-docker-user-service`)

1. Start the lab:
   ```bash
   tld start dkr-manage-rootless-docker-user-service
   ```
2. Complete the staged systemd user unit `$HOME/rl-labs/user-svc/.config/systemd/user/docker.service` with `dockerd-rootless.sh` and `Restart=always`, and record the `DOCKER_HOST` socket URI in `docker-host.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

