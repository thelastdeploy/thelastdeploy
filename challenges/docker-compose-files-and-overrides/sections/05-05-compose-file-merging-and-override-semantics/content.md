## Compose File Merging and Override Semantics

When Compose combines multiple files—either automatically (`compose.yaml` + `compose.override.yaml`) or explicitly (`-f base.yaml -f prod.yaml`)—later files merge into earlier ones using **type-specific rules**. Not every field merges the same way.

---

## 1. How Compose Merges Different Field Types

| Field Type | Example | Merge Behavior |
| :--- | :--- | :--- |
| **Single-value scalar** | `image`, `restart`, `user` | Later file **replaces** earlier value |
| **Command / entrypoint** | `command`, `entrypoint` | Later file **replaces** earlier value (does not append!) |
| **Mapping (key-value)** | `labels`, `environment` | Keys **merge**; matching keys are overwritten by later file |
| **Sequence (list)** | `ports`, `volumes`, `expose` | Items **concatenate** (and deduplicate where applicable) |

To replace a sequence or mapping instead of merging it, Compose also supports the YAML `!override` and `!reset` tags.

---

## Lab Tasks

### Task 1: Merge multiple Compose files (`dkr-merge-multiple-compose-files`)

1. Start the lab:

   ```bash
   tld start dkr-merge-multiple-compose-files
   ```

2. `$HOME/cmp-labs/merge/` contains `compose.yaml` and `compose.override.yaml`.
3. From `$HOME/cmp-labs/merge`, inspect the automatic merge, then start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate Compose merge behavior (`dkr-investigate-compose-merge-behavior`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-merge-behavior
   ```

2. `$HOME/cmp-labs/semantics/` contains `compose.yaml` and `compose.prod.yaml`.
3. From `$HOME/cmp-labs/semantics`, render the merged configuration of `compose.yaml` and `compose.prod.yaml` and inspect how `labels` (mapping) and `ports` (sequence) merged on `svc`.
4. Write the merged values to `$HOME/cmp-labs/merge_semantics.txt`:
   ```text
   label_a=<value>
   label_b=<value>
   label_c=<value>
   ports_count=<count>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Override Compose service settings (`dkr-override-compose-service-settings`)

1. Start the lab:

   ```bash
   tld start dkr-override-compose-service-settings
   ```

2. `$HOME/cmp-labs/override/compose.yaml` defines `api` with `command: ["sleep", "500"]` and `restart: "no"`.
3. Create `$HOME/cmp-labs/override/compose.prod.yaml` overriding `api` with `command: ["sleep", "1000"]` and `restart: unless-stopped`.
4. Render the merged configuration of `compose.yaml` and `compose.prod.yaml` to `$HOME/cmp-labs/override_rendered.yaml`, then start the overridden project in detached mode.
5. Validate your solution:

   ```bash
   tld check
   ```

