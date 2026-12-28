# Secrets and Sensitive Configuration

Storing passwords, API keys, or signing keys in plain `environment:` variables exposes them in `docker inspect`, `docker compose config`, process listings, and accidental debug dumps.

In single-host Docker Compose, the safer pattern is **file-based `secrets:`** mounted into `/run/secrets/<secret_name>`.

---

## Configuring Compose File-Based Secrets

```yaml
services:
  api:
    image: alpine:3.18.5
    secrets:
      - db_password
    command: ["sh", "-c", "sleep infinity"]

secrets:
  db_password:
    file: ./secrets/db_password.txt
```

Inside the `api` container, the secret is mounted read-only at `/run/secrets/db_password`. You can also customize the target path or permissions using long syntax:

```yaml
secrets:
  - source: db_password
    target: /run/secrets/app_db_pass
    mode: 0400
```

---

## Important Limitations of Standalone Compose Secrets

Unlike Docker Swarm or an enterprise secrets manager (HashiCorp Vault, AWS Secrets Manager):

- **Host-side storage:** In standalone Compose, `secrets:` simply bind-mounts a file from the host filesystem into `/run/secrets/`. It does **not** encrypt the secret at rest on the host.
- **No automatic rotation or audit trail:** Host file permissions (`chmod 0400`) and access control remain your responsibility, and `.gitignore` must exclude secret files from version control.

---

## Lab Tasks

### Task 1: Configure Compose Production Secrets (`dkr-configure-compose-production-secrets`)

1. Start the lab:
   ```bash
   tld start dkr-configure-compose-production-secrets
   ```
2. Configure top-level `secrets:` in `$HOME/cpd-labs/prod-secrets/compose.yaml` pointing to `./secrets/api_key.txt`, mount it into `api`, and start the stack.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Mount Secrets into Production Services (`dkr-mount-secrets-into-production-services`)

1. Start the lab:
   ```bash
   tld start dkr-mount-secrets-into-production-services
   ```
2. Mount `db_pass` into `backend` at custom target `/run/secrets/custom_db_pass` with `mode: 0400` in `$HOME/cpd-labs/mount-secrets/compose.yaml` and start the stack.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Audit Sensitive Compose Configuration (`dkr-audit-sensitive-compose-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-audit-sensitive-compose-configuration
   ```
2. Audit `$HOME/cpd-labs/audit-secrets/compose.yaml`, move the hardcoded `DB_PASSWORD` from `environment:` into a file-based Compose secret `./secrets/db_password.txt`, and restart the stack.
3. Validate your solution:
   ```bash
   tld check
   ```

