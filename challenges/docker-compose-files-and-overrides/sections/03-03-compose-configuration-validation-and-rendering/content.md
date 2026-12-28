## Compose Configuration Validation and Rendering

Before running `docker compose up -d`, use `docker compose config` to validate YAML syntax, verify Compose schema compliance, and render the final merged configuration.

---

## 1. Validating Without Printing (`--quiet`)

```bash
docker compose config --quiet
```

Exits `0` if valid and prints nothing; prints schema or YAML errors to stderr and exits non-zero if invalid.

---

## 2. Inspecting and Rendering the Resolved Model

`docker compose config` resolves all overrides, anchors, and defaults into a canonical Compose file:

```bash
# Render canonical YAML
docker compose config > rendered.yaml

# Render JSON for jq queries
docker compose config --format json | jq .

# List only service names
docker compose config --services
```

---

## Lab Tasks

### Task 1: Validate Compose configuration (`dkr-validate-compose-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-validate-compose-configuration
   ```

2. Validate `$HOME/cmp-labs/validate/compose.yaml` quietly.
3. Extract the sorted list of service names from the Compose configuration and save it to `$HOME/cmp-labs/services.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Render resolved Compose configuration (`dkr-render-resolved-compose-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-render-resolved-compose-configuration
   ```

2. `$HOME/cmp-labs/render/` contains both `compose.yaml` and `compose.override.yaml`.
3. From `$HOME/cmp-labs/render`, render the merged configuration to `$HOME/cmp-labs/rendered.yaml`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Diagnose Compose configuration errors (`dkr-diagnose-compose-configuration-errors`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-compose-configuration-errors
   ```

2. `$HOME/cmp-labs/broken/compose.yaml` fails validation when you run `docker compose config`.
3. Inspect the validation error for `$HOME/cmp-labs/broken/compose.yaml`, fix the invalid service property in `compose.yaml`, and confirm configuration validation passes.
4. Validate your solution:

   ```bash
   tld check
   ```

