# Production Deployment Capstone

A production-ready single-host Docker Compose deployment brings together every safeguard covered in this module:

1. **Explicit layered configuration:** `compose.yaml` + `compose.prod.yaml` invoked with `-f` (never relying on implicit `compose.override.yaml`).
2. **Prebuilt versioned images:** Deployed with `--no-build` using immutable tags.
3. **File-based secrets:** Sensitive values mounted into `/run/secrets/` rather than exposed in `environment:`.
4. **Network segmentation:** Internal backend/data services isolated on an `internal: true` network; only the `edge` reverse proxy publishes a host port.
5. **Operational resilience:** `restart: unless-stopped`, healthchecks, and pre-flight `docker compose config -q` validation.

---

## Lab Tasks

### Task 1: Deploy and Operate Production Compose Application (`dkr-deploy-and-operate-production-compose-application`)

1. Start the lab:
   ```bash
   tld start dkr-deploy-and-operate-production-compose-application
   ```
2. Complete `compose.prod.yaml` in `$HOME/cpd-labs/capstone` to wire `edge` (`nginx:alpine` on `8107:80`), internal `backend`, `app_internal` (`internal: true`), file-based secret `signing_key`, and `restart: unless-stopped`, then deploy with `--no-build` and verify `http://localhost:8107/`.
3. Validate your solution:
   ```bash
   tld check
   ```

