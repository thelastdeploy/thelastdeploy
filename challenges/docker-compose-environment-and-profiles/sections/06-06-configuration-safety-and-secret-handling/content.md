## Configuration Safety and Secret Handling

Hardcoding passwords or API keys in `compose.yaml` risks committing secrets to Git. Passing secrets via `environment:` also exposes them in plaintext to anyone who can run `docker inspect` or `docker compose config`.

---

## 1. Why Environment Variables Expose Secrets

Any variable placed in `environment:` (even via `${VAR}` interpolation) is stored in the container's metadata and visible in:

- `docker inspect <container>` (`.Config.Env`)
- `docker compose config`
- Child processes and crash dumps inside the container

---

## 2. Compose File-Based `secrets:` (and Its Limitations)

Compose supports a top-level `secrets:` section that mounts a host file into `/run/secrets/<secret_name>` inside the container:

```yaml
services:
  app:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    secrets:
      - db_password

secrets:
  db_password:
    file: ./db_password.txt
```

> **Important limitation:** In standalone Docker Compose (without Swarm), file-based `secrets:` is implemented as a **read-only bind mount** of the host file into `/run/secrets/`. It keeps secrets out of `docker inspect` `.Config.Env` and `compose.yaml`, but it is **not** encrypted in a Raft store like Docker Swarm secrets or managed by an external vault (such as HashiCorp Vault or AWS Secrets Manager).

---

## Lab Tasks

### Task 1: Prevent sensitive values in Compose files (`dkr-prevent-sensitive-values-in-compose-files`)

1. Start the lab:

   ```bash
   tld start dkr-prevent-sensitive-values-in-compose-files
   ```

2. `$HOME/ce-labs/safe-cfg/compose.yaml` currently hardcodes `API_KEY: "super-secret-inline"`.
3. Replace the hardcoded value in `compose.yaml` with `${API_KEY}`, put `API_KEY=externalized-key` in `$HOME/ce-labs/safe-cfg/.env`, and add `.env` to `$HOME/ce-labs/safe-cfg/.gitignore`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Identify secret exposure through environment variables (`dkr-identify-secret-exposure-through-environment-variables`)

1. Start the lab:

   ```bash
   tld start dkr-identify-secret-exposure-through-environment-variables
   ```

2. Project `ce-leak` is running service `app` with a secret passed via `environment:`.
3. Inspect the running `app` container's configuration to find the exposed secret key in `.Config.Env`, and record your audit in `$HOME/ce-labs/exposure_audit.txt`:
   ```text
   visible_in_docker_inspect=<yes|no>
   exposed_key=<key-name>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure Compose file-based secrets (`dkr-configure-compose-file-based-secrets`)

1. Start the lab:

   ```bash
   tld start dkr-configure-compose-file-based-secrets
   ```

2. `$HOME/ce-labs/file-secret/db_password.txt` exists on the host.
3. In `$HOME/ce-labs/file-secret/compose.yaml`, set `name: ce-file-secret`, define top-level `secrets:` pointing `db_password` to `file: ./db_password.txt`, and mount `db_password` into service `app` (`alpine:3.18.5`, `command: ["sleep", "1000"]`).
4. Start the project in detached mode and verify `/run/secrets/db_password` inside `app`.
5. Validate your solution:

   ```bash
   tld check
   ```

