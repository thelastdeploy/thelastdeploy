## Compose Project Naming and File Discovery

Docker Compose isolates resources by **project name** and discovers configuration files automatically unless overridden with `-f`, `-p`, or `--project-directory`.

---

## 1. How Compose Determines the Project Name

Priority order (highest to lowest):

1. `-p` / `--project-name` CLI flag
2. `COMPOSE_PROJECT_NAME` environment variable
3. Top-level `name:` field in `compose.yaml`
4. Parent directory name (normalized to lowercase alphanumeric)

Using `-p` lets you run multiple isolated instances of the exact same `compose.yaml` side by side:

```bash
docker compose -p cmp-alpha up -d
docker compose -p cmp-beta up -d
```

---

## 2. File Discovery and `-f` / `--project-directory`

- Without `-f`, Compose looks for `compose.yaml` (or `docker-compose.yml`) and automatically merges `compose.override.yaml` if present.
- When you pass `-f` explicitly (`-f compose.base.yaml -f compose.qa.yaml`), Compose **disables** automatic `compose.override.yaml` discovery and uses only the files you listed, in order.
- Relative paths inside a Compose file resolve relative to the **first `-f` file's directory**, unless you override the base path with `--project-directory <dir>`.

---

## Lab Tasks

### Task 1: Control Compose project name (`dkr-control-compose-project-name`)

1. Start the lab:

   ```bash
   tld start dkr-control-compose-project-name
   ```

2. From `$HOME/cmp-labs/naming`, start two independent detached instances of `compose.yaml` with project names `cmp-alpha` and `cmp-beta`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Select Compose files explicitly (`dkr-select-compose-files-explicitly`)

1. Start the lab:

   ```bash
   tld start dkr-select-compose-files-explicitly
   ```

2. `$HOME/cmp-labs/explicit/` contains `compose.base.yaml` and `compose.qa.yaml`.
3. Start project `cmp-explicit` in detached mode by explicitly selecting `compose.base.yaml` followed by `compose.qa.yaml`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate Compose project directory (`dkr-investigate-compose-project-directory`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-project-directory
   ```

2. `$HOME/cmp-labs/projdir/deploy/compose.yaml` lives inside a `deploy/` subdirectory.
3. From `$HOME/cmp-labs/projdir`, render `deploy/compose.yaml` in JSON format with the project directory set to `.` and save the output to `$HOME/cmp-labs/projdir_rendered.json`.
4. Validate your solution:

   ```bash
   tld check
   ```

