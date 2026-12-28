## Docker Client-Server Architecture

Docker uses a **client-server architecture**. The `docker` command you run in your terminal is only the **client**—it translates CLI arguments into HTTP API calls and sends them to the **server** (`dockerd`).

---

## 1. The Client (`docker`) vs. The Server (`dockerd`)

- **Client binary**: Typically installed at `/usr/bin/docker`. It can run on your laptop, inside a CI runner, or on the same host as the daemon.
- **Server daemon**: `dockerd` listens for incoming API requests and executes them.
- **Communication channel**: By default on Linux, the client connects to `dockerd` through the Unix domain socket at `/var/run/docker.sock`.

You can override which daemon the CLI talks to by setting the `DOCKER_HOST` environment variable (for example, `DOCKER_HOST=unix:///var/run/docker.sock` or `ssh://user@remote-host`) or by using `docker context`.

> **Security note:** Anyone who can read and write to `/var/run/docker.sock` can instruct `dockerd` to start privileged containers and mount the host filesystem. Treat socket access as equivalent to `root` access.

---

## 2. Inspecting Client and Server Versions

`docker version` queries both the local CLI and the remote (or local) `dockerd` server and prints their versions separately:

```bash
docker version
```

Because `docker` is a client talking to an API, you can format the output with Go templates to extract exact fields:

```bash
# Server Engine version
docker version --format '{{.Server.Version}}'

# Negotiated Server API version
docker version --format '{{.Server.APIVersion}}'

# Client version
docker version --format '{{.Client.Version}}'
```

If `dockerd` is stopped or unreachable, `docker version` still prints the `Client:` block, followed by an error saying it cannot connect to the Docker daemon at `unix:///var/run/docker.sock`.

---

## 3. Inspecting Engine-Wide Configuration with `docker info`

While `docker version` shows build and API versions, `docker info` returns a full snapshot of the **server's** runtime environment:

- **Storage Driver** (`{{.Driver}}`): How image layers and container filesystems are stored (e.g., `overlay2` or `vfs`).
- **Cgroup Driver** (`{{.CgroupDriver}}`): How resource limits are enforced (`systemd` or `cgroupfs`).
- **Default Runtime** (`{{.DefaultRuntime}}`): The OCI runtime used to spawn containers (typically `runc`).
- **Logging Driver** (`{{.LoggingDriver}}`): Default log driver for containers (typically `json-file`).

```bash
docker info --format 'Driver={{.Driver}} Cgroup={{.CgroupDriver}} Runtime={{.DefaultRuntime}}'
```

---

## Lab Tasks

### Task 1: Identify Docker client and server (`dkr-identify-docker-client-and-server`)

1. Start the lab:

   ```bash
   tld start dkr-identify-docker-client-and-server
   ```

2. Locate the `docker` client binary path and verify the Docker daemon Unix socket at `/var/run/docker.sock`.
3. Create `$HOME/docker-arch` and write two lines to `$HOME/docker-arch/client_server.txt`:
   - Line 1: `client=<path-to-docker-binary>`
   - Line 2: `socket=/var/run/docker.sock`
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Inspect Docker Engine version (`dkr-inspect-docker-engine-version`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-docker-engine-version
   ```

2. Use `docker version --format` to inspect the Server Engine version and Server API version.
3. Save the Server Engine version to `$HOME/docker-arch/server_version.txt` and the Server API version to `$HOME/docker-arch/api_version.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare client and server info (`dkr-compare-client-and-server-info`)

1. Start the lab:

   ```bash
   tld start dkr-compare-client-and-server-info
   ```

2. Use `docker info --format` to inspect the server's Storage Driver (`{{.Driver}}`), Cgroup Driver (`{{.CgroupDriver}}`), and Default Runtime (`{{.DefaultRuntime}}`).
3. Write them to `$HOME/docker-arch/engine_info.txt` in `key=value` format (one per line):
   ```text
   driver=<storage-driver>
   cgroup=<cgroup-driver>
   runtime=<default-runtime>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

