## Compose Specification and File Structure

Modern Docker Compose uses the **Compose Specification** executed by the `docker compose` CLI v2 plugin (replacing the legacy Python `docker-compose` v1 binary).

---

## 1. Canonical Filenames and the Obsolete `version:` Field

- **Preferred filename**: `compose.yaml` (or `compose.yml`). Compose still supports `docker-compose.yml` / `docker-compose.yaml` for backward compatibility, but `compose.yaml` is the modern standard.
- **No `version:` field needed**: In the Compose Specification, the top-level `version:` attribute is **obsolete** and ignored (modern `docker compose` emits a warning if it is present). Omit `version:` in new files.

---

## 2. Top-Level Elements of `compose.yaml`

A Compose file declares a multi-container application using these top-level keys:

```yaml
name: my-project

services:
  web:
    image: nginx:alpine
    ports:
      - "8090:80"

x-defaults:
  restart: unless-stopped
```

- **`name`**: Optional explicit project name (defaults to the parent directory name).
- **`services`**: Required mapping of service definitions.
- **`networks` / `volumes` / `configs` / `secrets`**: Top-level resource declarations.
- **`include`**: Compose other Compose files modularly.
- **`x-*` extension fields**: Custom metadata blocks ignored by Compose, commonly paired with YAML anchors (`&` / `*`) for configuration reuse.

