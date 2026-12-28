## Compose Storage Model

Docker Compose models storage in two places: **top-level `volumes:`** (which declares named volumes managed by the project) and **service-level `volumes:`** (which attaches volumes, bind mounts, or `tmpfs` mounts to specific container paths).

---

## 1. Short Syntax vs. Long Syntax

- **Short syntax**: `source:target[:mode]` (e.g., `app-data:/var/lib/app` or `./config:/etc/app:ro`).
- **Long syntax**: Explicit YAML mapping with `type` (`volume`, `bind`, `tmpfs`), `source`, `target`, `read_only`, and driver/mount-specific options (`volume:`, `bind:`, `tmpfs:`).

```yaml
services:
  app:
    image: alpine:3.18.5
    volumes:
      - type: volume
        source: app-data
        target: /var/lib/app

volumes:
  app-data:
```

---

## 2. Project Lifecycle and Data Safety

- `docker compose down` stops and removes containers and networks, **preserving** named volumes.
- `docker compose down -v` deletes managed project volumes—while **preserving** `external: true` volumes.

