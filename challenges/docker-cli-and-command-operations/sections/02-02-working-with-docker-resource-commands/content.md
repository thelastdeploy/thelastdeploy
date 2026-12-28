## Working with Docker Resource Commands

Every core Docker resource—containers, images, volumes, and networks—shares a consistent set of lifecycle verbs: `ls`, `create`, `inspect`, and `rm`.

---

## 1. Listing and Counting Resources

Use `-q` (`--quiet`) to return only resource IDs or names, which is ideal for counting and scripting:

```bash
docker container ls -aq | wc -l
docker image ls -q | wc -l
docker network ls -q | wc -l
docker volume ls -q | wc -l
```

---

## 2. Creating and Wiring Resources Together

A typical application workload combines a dedicated network, a persistent volume, and a configured container:

```bash
docker volume create app-data
docker network create app-net
docker run -d --name app-worker --network app-net -v app-data:/data alpine:3.18.5 sleep 1000
```

---

## 3. Common `docker container run` Options

Important operational flags for `docker run`:

- `-d` / `--detach`: Run in the background.
- `-e KEY=VALUE` / `--env`: Set environment variables inside the container.
- `-l KEY=VALUE` / `--label`: Attach metadata labels for filtering and organization.
- `--restart unless-stopped`: Configure the restart policy.
- `-h NAME` / `--hostname`: Set the container's internal hostname.

---

## Lab Tasks

### Task 1: Inspect Docker resource commands (`dkr-inspect-docker-resource-commands`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-docker-resource-commands
   ```

2. Count the total containers (including stopped), images, and networks on the host.
3. Write the counts to `$HOME/docker-cli/resource_counts.txt`:
   ```text
   containers=<count>
   images=<count>
   networks=<count>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Manage resources with Docker CLI (`dkr-manage-resources-with-docker-cli`)

1. Start the lab:

   ```bash
   tld start dkr-manage-resources-with-docker-cli
   ```

2. Remove the legacy container `cli-manage-old`.
3. Create a volume named `cli-app-data` and a bridge network named `cli-app-net`.
4. Run a detached `alpine:3.18.5` container named `cli-app-worker` attached to `cli-app-net` with `cli-app-data` mounted at `/data`, running `sleep 1000`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Use Docker command options (`dkr-use-docker-command-options`)

1. Start the lab:

   ```bash
   tld start dkr-use-docker-command-options
   ```

2. Run a detached `alpine:3.18.5` container named `cli-opts-app` executing `sleep 1000` with all of the following options:
   - Environment variable: `APP_ENV=staging`
   - Label: `team=platform`
   - Restart policy: `unless-stopped`
   - Hostname: `worker-01`
3. Validate your solution:

   ```bash
   tld check
   ```

