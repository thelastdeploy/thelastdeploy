## Docker Service Management

Docker Engine runs as a `systemd` service (`docker.service`), paired with `docker.socket` for socket activation and `containerd.service` for container supervision.

---

## 1. Starting, Stopping, and Checking `docker.service`

Common `systemctl` commands for managing Docker:

```bash
# Start Docker
sudo systemctl start docker.service

# Stop Docker (and its socket if you want to prevent socket auto-activation)
sudo systemctl stop docker.service docker.socket

# Restart Docker after configuration changes
sudo systemctl restart docker.service

# Check active state
systemctl is-active docker.service
```

> **Socket activation note:** When `docker.socket` is active and `docker.service` is stopped, running a `docker` CLI command automatically triggers `systemd` to start `docker.service`.

---

## 2. Enabling Docker at Boot

To ensure Docker starts automatically whenever the host boots:

```bash
sudo systemctl enable docker.service
systemctl is-enabled docker.service
```

To disable automatic startup:

```bash
sudo systemctl disable docker.service
```

---

## 3. Investigating Service Failures

When `docker.service` fails to start, `systemctl status docker` and `journalctl` show the exact reason:

```bash
systemctl status docker.service --no-pager
journalctl -u docker.service -n 30 --no-pager
```

The most common startup failure is a malformed or invalid `/etc/docker/daemon.json` file.

---

## Lab Tasks

### Task 1: Manage Docker service (`dkr-manage-docker-service`)

1. Start the lab:

   ```bash
   tld start dkr-manage-docker-service
   ```

2. `docker.service` and `docker.socket` are currently stopped. Start `docker.service` via `systemd`.
3. Verify `docker.service` is active and `docker info` succeeds.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Enable Docker at boot (`dkr-enable-docker-at-boot`)

1. Start the lab:

   ```bash
   tld start dkr-enable-docker-at-boot
   ```

2. `docker.service` is currently disabled at boot. Enable it via `systemd` so it starts automatically on boot.
3. Verify `docker.service` reports as `enabled`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate Docker service failures (`dkr-investigate-docker-service-failures`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-docker-service-failures
   ```

2. `docker.service` is failing to start. Inspect the `systemd` service status and journal logs to find the root cause.
3. Fix or remove the broken `/etc/docker/daemon.json` configuration and restart `docker.service`.
4. Confirm `docker.service` is active and `docker info` succeeds.
5. Validate your solution:

   ```bash
   tld check
   ```

