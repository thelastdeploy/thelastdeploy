## Docker CLI Productivity and Automation

Combining `--filter`, `-q`, `--format`, and `jq` turns the Docker CLI into a fast automation tool for bulk cleanup, health checks, and host inventory reporting.

---

## 1. Command Chaining with `-q` and `$()`

Command substitution (`$(...)`) lets you pass filtered IDs from `docker ps -aq` directly into `docker rm`, `docker stop`, or `docker inspect`:

```bash
# Remove only exited containers matching a prefix
docker rm $(docker ps -aq --filter name=cli-chain- --filter status=exited)
```

> **Safety tip:** Always test your `docker ps -aq --filter ...` query first before wrapping it in `docker rm` or `docker rm -f`, so you don't accidentally remove unrelated containers.

---

## 2. Automating Resource Inspection in Loops

When you need to inspect or summarize multiple containers, loop over `docker ps -q`:

```bash
for cid in $(docker ps -q --filter name=cli-auto-); do
  docker inspect "$cid" --format '{{.Name}}:{{.State.Status}}' | sed 's|^/||'
done
```

---

## 3. Building a JSON Resource Inventory

Combining `jq -n` with `docker ... -q | wc -l` produces clean, machine-readable inventory reports for audits and monitoring scripts:

```bash
jq -n \
  --argjson running "$(docker ps -q | wc -l)" \
  --argjson images "$(docker image ls -q | wc -l)" \
  --argjson volumes "$(docker volume ls -q | wc -l)" \
  '{running_containers: $running, images: $images, volumes: $volumes}'
```

---

## Lab Tasks

### Task 1: Use Docker command chaining (`dkr-use-docker-command-chaining`)

1. Start the lab:

   ```bash
   tld start dkr-use-docker-command-chaining
   ```

2. Three exited containers (`cli-chain-1`, `cli-chain-2`, `cli-chain-3`) and one running container (`cli-chain-keep`) exist.
3. Use command chaining to remove **only** the exited `cli-chain-` containers while leaving `cli-chain-keep` running.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Automate resource inspection with CLI (`dkr-automate-resource-inspection-with-cli`)

1. Start the lab:

   ```bash
   tld start dkr-automate-resource-inspection-with-cli
   ```

2. Two containers (`cli-auto-a` and `cli-auto-b`) are running.
3. Iterate over all running `cli-auto-` containers and write `<name>:<status>` (without a leading `/`, sorted) to `$HOME/docker-cli/auto_health.txt`:
   ```text
   cli-auto-a:running
   cli-auto-b:running
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Build CLI resource inventory (`dkr-build-cli-resource-inventory`)

1. Start the lab:

   ```bash
   tld start dkr-build-cli-resource-inventory
   ```

2. Generate a JSON inventory at `$HOME/docker-cli/inventory.json` with integer fields:
   - `running_containers` (count of running containers)
   - `images` (count of local images)
   - `volumes` (count of local volumes)
3. Validate your solution:

   ```bash
   tld check
   ```

