## Docker Daemon and Engine

On a Linux host, Docker Engine runs as background system daemons—primarily **`dockerd`** and **`containerd`**—managed by **`systemd`**. Knowing how to inspect these processes, check their `systemd` unit, and read `/etc/docker/daemon.json` is essential for diagnosing engine-level issues.

---

## 1. The `dockerd` and `containerd` Processes

When Docker Engine is running, you will see at least two core daemon processes in the host process table:

- **`dockerd`**: The Docker daemon serving `/var/run/docker.sock`.
- **`containerd`**: The container supervisor daemon that `dockerd` communicates with over `/run/containerd/containerd.sock`.

You can inspect them using `pgrep` or `ps`:

```bash
pgrep -a dockerd
pgrep -a containerd
```

Or view both together:

```bash
ps -ef | grep -E 'dockerd|containerd' | grep -v grep
```

---

## 2. Managing Docker with `systemd`

On modern Linux distributions, `docker.service` is the `systemd` unit that starts and supervises `dockerd` (and depends on `containerd.service` and `docker.socket`).

Useful `systemd` inspection commands:

```bash
# Quick health check ("active" if running)
systemctl is-active docker

# Detailed service status and recent logs
systemctl status docker --no-pager

# Machine-readable properties (MainPID, ActiveState, FragmentPath)
systemctl show docker.service -p ActiveState -p MainPID -p FragmentPath
```

To view daemon logs when troubleshooting startup failures:

```bash
journalctl -u docker.service -n 50 --no-pager
```

---

## 3. Daemon Configuration (`/etc/docker/daemon.json`)

Docker daemon settings are configured in `/etc/docker/daemon.json` (JSON format). Common settings include:

- `log-driver` and `log-opts`: Default container logging driver and rotation limits (e.g., `max-size`, `max-file`).
- `storage-driver`: Storage backend such as `overlay2`.
- `live-restore`: Allows containers to remain running if `dockerd` restarts.
- `insecure-registries` / `registry-mirrors`: Custom registry settings.

Example `/etc/docker/daemon.json`:

```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
```

> **Common mistake:** Invalid JSON syntax (such as a trailing comma) in `/etc/docker/daemon.json` will prevent `dockerd` from starting. Always validate with `jq . /etc/docker/daemon.json` before restarting `docker.service`.

---

## Lab Tasks

### Task 1: Inspect Docker daemon process (`dkr-inspect-docker-daemon-process`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-docker-daemon-process
   ```

2. Find the running `dockerd` PID and `containerd` PID.
3. Save the `dockerd` PID to `$HOME/docker-arch/dockerd.pid` and the `containerd` PID to `$HOME/docker-arch/containerd.pid`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Inspect Docker daemon service (`dkr-inspect-docker-daemon-service`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-docker-daemon-service
   ```

2. Inspect the `docker.service` `systemd` unit properties for `ActiveState` and `FragmentPath`.
3. Save the `ActiveState` value to `$HOME/docker-arch/service_state.txt` and the `FragmentPath` value (the unit file path) to `$HOME/docker-arch/service_unit.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Check Docker Engine status (`dkr-check-docker-engine-status`)

1. Start the lab:

   ```bash
   tld start dkr-check-docker-engine-status
   ```

2. Check that the `docker` service is active via `systemd` and retrieve the engine's `ServerVersion`.
3. Write both values to `$HOME/docker-arch/engine_status.txt`:
   ```text
   state=<systemd-active-state>
   version=<server-version>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Investigate daemon configuration (`dkr-investigate-daemon-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-daemon-configuration
   ```

2. Inspect `/etc/docker/daemon.json`.
3. Extract the configured `log-driver` and `log-opts["max-size"]` values and write them to `$HOME/docker-arch/daemon_config.txt`:
   ```text
   log_driver=<log-driver>
   max_size=<max-size>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

