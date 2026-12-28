## Storage Options and Permissions

Compose long-syntax `volume:` options let you mount a specific subdirectory of a volume (`subpath`), disable automatic copying of image files (`nocopy`), and manage non-root container permissions cleanly.

---

## 1. Mounting a Volume Subpath (`subpath:`)

When multiple services share one large volume, `subpath` mounts only a specific subdirectory inside that volume:

```yaml
services:
  app:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    volumes:
      - type: volume
        source: cs-subpath-vol
        target: /app/data
        volume:
          subpath: sub/data
```

---

## 2. Disabling Initial Copy (`nocopy: true`)

By default, mounting an empty named volume over a non-empty image directory copies the image's files into the volume. Setting `volume: {nocopy: true}` disables that behavior.

---

## 3. Troubleshooting Volume Permissions in Compose

If a service runs as a non-root user (`user: "1000:1000"`) and its mounted volume is owned by `root:root` (`0700`), fix ownership using a one-off root run:

```bash
docker compose run --rm --user 0:0 app chown -R 1000:1000 /data
```

---

## Lab Tasks

### Task 1: Configure Compose volume subpath (`dkr-configure-compose-volume-subpath`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-volume-subpath
   ```

2. External volume `cs-subpath-vol` contains `/sub/data/hello.txt` (`subpath-ok`).
3. In `$HOME/cs-labs/subpath/compose.yaml`, set `name: cs-subpath`, declare `cs-subpath-vol` as `external: true`, and mount only `sub/data` at `/app/data` on service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) using `volume: {subpath: sub/data}`.
4. Start the project in detached mode.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure volume mount options (`dkr-configure-volume-mount-options`)

1. Start the lab:

   ```bash
   tld start dkr-configure-volume-mount-options
   ```

2. In `$HOME/cs-labs/opts/compose.yaml`, set `name: cs-opts`, declare volume `opt-vol`, and mount it on service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) at `/opt/app` with `volume: {nocopy: true}`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Troubleshoot Compose volume permissions (`dkr-troubleshoot-compose-volume-permissions`)

1. Start the lab:

   ```bash
   tld start dkr-troubleshoot-compose-volume-permissions
   ```

2. Project `cs-perm` (`$HOME/cs-labs/perm/compose.yaml`) runs `app` as `user: "1000:1000"` with `/data` owned by `root:root` (`0700`).
3. Fix the ownership of `/data` inside the volume to `1000:1000` (using root privileges in a one-off container or exec), then write `perm-fixed` to `/data/ok.txt` as the `app` service's default user (`1000:1000`).
4. Validate your solution:

   ```bash
   tld check
   ```

