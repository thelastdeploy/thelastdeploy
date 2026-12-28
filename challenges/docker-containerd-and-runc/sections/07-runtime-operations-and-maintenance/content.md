# Runtime Operations and Maintenance

Operating `containerd` and `runc` reliably requires visibility into active daemon configuration, loaded plugins (snapshotters, runtimes, content stores), and component health.

---

## Inspecting containerd Configuration & Plugins

```bash
# View effective containerd configuration (or /etc/containerd/config.toml)
containerd config dump

# List all loaded containerd plugins and their status (ok vs. error)
ctr plugins ls
```

---

## Lab Tasks

### Task 1: Inspect containerd Runtime Configuration (`dkr-inspect-containerd-runtime-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-containerd-runtime-configuration
   ```
2. Dump `containerd`'s effective configuration (`containerd config dump`) and save it to `$HOME/cr-labs/ctrd-cfg/config.toml`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Review containerd Runtime Plugin Status (`dkr-review-containerd-runtime-plugin-status`)

1. Start the lab:
   ```bash
   tld start dkr-review-containerd-runtime-plugin-status
   ```
2. Inspect `ctr plugins ls` and save the loaded `overlayfs` snapshotter and `runc` runtime plugin lines to `$HOME/cr-labs/plugins/plugins.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Build Container Runtime Health Report (`dkr-build-container-runtime-health-report`)

1. Start the lab:
   ```bash
   tld start dkr-build-container-runtime-health-report
   ```
2. Create an executable health-check script `$HOME/cr-labs/rt-health/runtime-health.sh` that verifies `docker info`, `ctr version`, and `runc --version` and writes `status=HEALTHY` to `health-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

