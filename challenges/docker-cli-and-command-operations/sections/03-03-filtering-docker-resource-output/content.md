## Filtering Docker Resource Output

When a host runs dozens of containers or stores many images, `--filter` (`-f`) narrows CLI output on the server side before it reaches your terminal.

---

## 1. Filtering Containers by Status and Name

`docker ps -a` accepts multiple `--filter` flags:

```bash
# Running containers only
docker ps -a --filter status=running

# Exited containers matching a name prefix
docker ps -a --filter name=cli- --filter status=exited
```

Common status values: `created`, `running`, `paused`, `restarting`, `exited`, `dead`.

---

## 2. Filtering Resources by Label

Labels (`key=value`) are the cleanest way to group resources across environments or teams:

```bash
docker ps -a --filter label=env=prod --format '{{.Names}}'
docker volume ls --filter label=env=prod --format '{{.Name}}'
```

You can also filter by label key presence alone (`--filter label=env`) regardless of value.

---

## 3. Filtering Images by Reference

`docker images --filter reference='<pattern>'` matches repository and tag patterns using wildcards:

```bash
docker images --filter reference='alpine:*' --format '{{.Repository}}:{{.Tag}}'
```

---

## Lab Tasks

### Task 1: Filter containers by status (`dkr-filter-containers-by-status`)

1. Start the lab:

   ```bash
   tld start dkr-filter-containers-by-status
   ```

2. Two `cli-` containers are running (`cli-web-1`, `cli-web-2`) and one is exited (`cli-job-done`).
3. Filter containers with `--filter name=cli-` and `--filter status=running` (sorted) into `$HOME/docker-cli/running.txt`, and `--filter name=cli-` with `--filter status=exited` into `$HOME/docker-cli/exited.txt` (names only, one per line).
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Filter Docker resources by label (`dkr-filter-docker-resources-by-label`)

1. Start the lab:

   ```bash
   tld start dkr-filter-docker-resources-by-label
   ```

2. Several containers and volumes are seeded with `env=prod` or `env=dev` labels.
3. Filter containers with `--filter label=env=prod` and save their sorted names to `$HOME/docker-cli/prod_containers.txt`.
4. Filter volumes with `--filter label=env=prod` and save their sorted names to `$HOME/docker-cli/prod_volumes.txt`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Filter images by reference (`dkr-filter-images-by-reference`)

1. Start the lab:

   ```bash
   tld start dkr-filter-images-by-reference
   ```

2. List all `alpine` image references (`repository:tag`) on the host using a reference filter.
3. Save the sorted output to `$HOME/docker-cli/alpine_images.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

