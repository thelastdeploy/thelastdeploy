## Formatting and Customizing Output

The Docker CLI uses **Go templates** in `--format` to let you reshape tables, extract nested fields from `docker inspect`, or emit machine-readable JSON for downstream tools like `jq`.

---

## 1. Customizing `docker ps` Columns

Default `docker ps` output can wrap awkwardly on narrow terminals. Use `--format` to select exact fields:

```bash
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.State}}'
```

Or omit `table` for delimiter-separated output suitable for scripts:

```bash
docker ps --format '{{.Names}}|{{.Image}}|{{.State}}'
```

---

## 2. Extracting Nested Fields with `docker inspect --format`

`docker inspect` returns a rich JSON array, and `--format` lets you pull out nested attributes directly:

```bash
# Container IP address across attached networks
docker inspect my-app --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'

# Restart count
docker inspect my-app --format '{{.RestartCount}}'

# Specific label value (use `index` when keys contain dots or hyphens)
docker inspect my-app --format '{{index .Config.Labels "tier"}}'
```

---

## 3. Generating JSON Output (`{{json .}}`)

For reliable parsing in shell scripts or CI pipelines, use `{{json .}}`:

```bash
docker ps --filter name=my-app --format '{{json .}}' | jq '{Names, Image, State}'
```

---

## Lab Tasks

### Task 1: Format container list output (`dkr-format-container-list-output`)

1. Start the lab:

   ```bash
   tld start dkr-format-container-list-output
   ```

2. Two containers (`cli-fmt-api` and `cli-fmt-db`) are running. List only `cli-fmt-` containers formatted as `<name>|<image>|<state>` (one per line).
3. Save the sorted output to `$HOME/docker-cli/formatted_ps.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Extract container inspection fields (`dkr-extract-container-inspection-fields`)

1. Start the lab:

   ```bash
   tld start dkr-extract-container-inspection-fields
   ```

2. A container named `cli-inspect-target` is running. Inspect its IP address, `RestartCount`, and `tier` label.
3. Write them to `$HOME/docker-cli/inspect_fields.txt`:
   ```text
   ip=<ip-address>
   restarts=<restart-count>
   tier=<tier-label>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Generate machine-readable resource output (`dkr-generate-machine-readable-resource-output`)

1. Start the lab:

   ```bash
   tld start dkr-generate-machine-readable-resource-output
   ```

2. A container named `cli-json-target` is running. Generate a JSON object for `cli-json-target` from `docker ps` and save it to `$HOME/docker-cli/container.json`.
3. Verify the file contains valid JSON.
4. Validate your solution:

   ```bash
   tld check
   ```

