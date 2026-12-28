## Env Files and Configuration Sources

Docker Compose separates **interpolation sources** (`.env` and `--env-file`) from **container runtime env files** (`env_file:` inside a service).

---

## 1. Project `.env` vs. CLI `--env-file` vs. Service `env_file:`

| Source | Purpose | Auto-Loaded? |
| :--- | :--- | :--- |
| **Project `.env`** | Supplies variables for `${VAR}` interpolation in `compose.yaml` | Yes (from project directory) |
| **CLI `--env-file`** | Replaces `.env` for `${VAR}` interpolation | Only when passed via `--env-file` |
| **Service `env_file:`** | Injects variables directly into a container's runtime `env` | Yes (per service) |

---

## 2. Variable Precedence

When the same variable is set in multiple places for interpolation:

1. **Shell environment variables** (highest priority)
2. `--env-file` (or `.env` if `--env-file` is not used)
3. Default value (`${VAR:-default}`)

---

## Lab Tasks

### Task 1: Create Compose .env file (`dkr-create-compose-env-file`)

1. Start the lab:

   ```bash
   tld start dkr-create-compose-env-file
   ```

2. `$HOME/ce-labs/dotenv/compose.yaml` uses `${TAG}` and `${APP_ENV}`.
3. Create `$HOME/ce-labs/dotenv/.env` setting `TAG=3.18.5` and `APP_ENV=staging`.
4. Render the resolved configuration in JSON format from `$HOME/ce-labs/dotenv` to `$HOME/ce-labs/dotenv_rendered.json`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Load alternate Compose env file (`dkr-load-alternate-compose-env-file`)

1. Start the lab:

   ```bash
   tld start dkr-load-alternate-compose-env-file
   ```

2. `$HOME/ce-labs/alt-env/` contains `compose.yaml` and `qa.env`.
3. Render the resolved configuration in JSON format using `qa.env` as the env file and save the output to `$HOME/ce-labs/alt_rendered.json`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate env file precedence (`dkr-investigate-env-file-precedence`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-env-file-precedence
   ```

2. `$HOME/ce-labs/prec/.env` sets `MODE=from_dotenv`.
3. From `$HOME/ce-labs/prec`, render the Compose configuration with `MODE=from_shell` set in your shell and observe which value wins.
4. Record your findings in `$HOME/ce-labs/prec_report.txt`:
   ```text
   shell_overrides_dotenv=<yes|no>
   resolved_mode=<value>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

