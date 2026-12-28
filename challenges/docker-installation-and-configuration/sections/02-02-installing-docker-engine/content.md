## Installing Docker Engine

Once Docker's official APT repository is configured, you can install and verify all four core Docker Engine packages.

---

## 1. Inspecting Repository and Installed Packages

On Ubuntu/Debian systems, Docker's APT source lives in `/etc/apt/sources.list.d/docker.list`:

```bash
cat /etc/apt/sources.list.d/docker.list
```

To install the official packages:

```bash
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
```

You can verify installed package names and versions using `dpkg-query`:

```bash
dpkg-query -W -f='${Package} ${Version}\n' docker-ce docker-ce-cli containerd.io docker-compose-plugin
```

---

## 2. Verifying the Installation

After installation, confirm that:

1. The CLI and Compose plugin respond:
   ```bash
   docker --version
   docker compose version
   ```
2. The daemon can pull/use an image and execute a container end-to-end:
   ```bash
   docker run --rm alpine:3.18.5 echo "docker-ok"
   ```

---

## Lab Tasks

### Task 1: Install and verify Docker Engine packages (`dkr-install-docker-engine`)

1. Start the lab:

   ```bash
   tld start dkr-install-docker-engine
   ```

2. Inspect `/etc/apt/sources.list.d/docker.list` and ensure `docker-ce`, `docker-ce-cli`, `containerd.io`, and `docker-compose-plugin` are installed.
3. Record the installed package names and versions (one `<package> <version>` per line) into `$HOME/docker-install/packages.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Verify Docker installation end-to-end (`dkr-verify-docker-installation`)

1. Start the lab:

   ```bash
   tld start dkr-verify-docker-installation
   ```

2. Verify that `docker` and the Compose v2 plugin respond.
3. Run a temporary `alpine:3.18.5` container that prints `docker-ok`, and save that output to `$HOME/docker-install/verify.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

