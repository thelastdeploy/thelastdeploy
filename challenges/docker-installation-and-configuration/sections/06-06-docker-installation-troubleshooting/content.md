## Docker Installation Troubleshooting

When `docker ps` or `docker run` fails right after installation or a configuration change, a systematic diagnostic checklist quickly narrows down whether the problem is the CLI, the `systemd` service, socket permissions, or `/etc/docker/daemon.json`.

---

## 1. Systematic Diagnostic Checklist

Work from the bottom of the stack upward:

1. **Is the `docker` CLI installed?**
   ```bash
   which docker && docker --version
   ```
2. **Is `docker.service` active?**
   ```bash
   systemctl is-active docker.service
   ```
3. **Does `/var/run/docker.sock` exist with `root:docker` ownership?**
   ```bash
   ls -l /var/run/docker.sock
   ```
4. **Is `/etc/docker/daemon.json` valid?**
   ```bash
   dockerd --validate --config-file /etc/docker/daemon.json
   ```
5. **What do the daemon logs say?**
   ```bash
   journalctl -u docker.service -n 30 --no-pager
   ```

---

## 2. Recovering From Invalid `daemon.json` Options

Even when `/etc/docker/daemon.json` is syntactically valid JSON, an unrecognized directive (for example, `"unknown-option": "broken"`) causes `dockerd` to exit immediately with a fatal configuration error.

Running `dockerd --validate --config-file /etc/docker/daemon.json` pinpoints the invalid directive before you restart `docker.service`. Once the invalid key is removed, `systemctl start docker.service` brings the daemon back online.

---

## Lab Tasks

### Task 1: Diagnose Docker installation (`dkr-diagnose-docker-installation`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-docker-installation
   ```

2. `docker.service` and `docker.socket` have been stopped. Check the service status to confirm, then start `docker.service`.
3. Verify `/var/run/docker.sock` exists and retrieve the Docker Engine server version.
4. Write a diagnostic summary to `$HOME/docker-install/diag.txt`:
   ```text
   service=active
   socket=/var/run/docker.sock
   server_version=<server-version>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Recover Docker daemon startup (`dkr-recover-docker-daemon-startup`)

1. Start the lab:

   ```bash
   tld start dkr-recover-docker-daemon-startup
   ```

2. `docker.service` is failing to start due to an invalid directive in `/etc/docker/daemon.json`.
3. Inspect the `systemd` journal logs and validate `/etc/docker/daemon.json` to identify the invalid option.
4. Remove the invalid option from `/etc/docker/daemon.json` (keeping valid JSON), verify configuration validation passes, and start `docker.service`.
5. Validate your solution:

   ```bash
   tld check
   ```

