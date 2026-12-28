## Container Storage and Persistence

By default, every file created inside a container lives in its **writable container layer**. That layer is tightly coupled to the container's lifecycle—when you run `docker rm`, all data written inside it is permanently lost.

---

## 1. Ephemeral Storage vs. Persistent Volumes

| Storage Type | Managed By | Survives `docker rm`? | Best For |
| :--- | :--- | :--- | :--- |
| **Container Layer** | `dockerd` | No | Temporary scratch files, caches |
| **Named Volume** | Docker (`docker volume`) | Yes | Databases, stateful app data, shared storage |
| **Bind Mount** | Host filesystem | Yes | Local dev source code, host config files |

---

## 2. Why Named Volumes Are Preferred

Named volumes are stored under Docker's managed area (typically `/var/lib/docker/volumes/<name>/_data`), work consistently across Linux/macOS/Windows, can be backed up or migrated via containers, and are safe from accidental host path typos.

