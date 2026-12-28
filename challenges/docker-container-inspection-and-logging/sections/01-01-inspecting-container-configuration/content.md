## Inspecting Container Configuration

`docker inspect` returns the complete runtime and configuration JSON for any container—whether running or stopped. Using `--format` or `jq`, you can quickly verify environment variables, labels, network attachments, IP addresses, and volume mounts.

---

## 1. Inspecting Image, Env, and Labels

```bash
docker inspect my-app --format '{{.Config.Image}}'
docker inspect my-app --format '{{range .Config.Env}}{{println .}}{{end}}'
docker inspect my-app --format '{{index .Config.Labels "owner"}}'
```

---

## 2. Inspecting Network and Mount Settings

```bash
docker inspect my-app --format '{{json .NetworkSettings.Networks}}' | jq .
docker inspect my-app --format '{{json .Mounts}}' | jq .
```

---

## Lab Tasks

### Task 1: Inspect container configuration (`dkr-inspect-container-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-container-configuration
   ```

2. Container `insp-cfg-app` is running. Inspect its image, `APP_PORT` environment variable, and `owner` label.
3. Write them to `$HOME/insp-labs/cfg_info.txt`:
   ```text
   image=<image>
   app_port=<port>
   owner=<owner-label>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate container network and mount settings (`dkr-investigate-container-network-and-mount-settings`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-container-network-and-mount-settings
   ```

2. Container `insp-net-app` is running. Inspect its attached custom network name, IP address on that network, and mount destination.
3. Write them to `$HOME/insp-labs/net_mount.txt`:
   ```text
   network=<network-name>
   ip=<ip-address>
   mount_dest=<destination-path>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

