# Rootless Container Architecture

In a traditional ("rootful") Docker installation, `dockerd` runs as `root` on the host, and `UID 0` inside a container maps directly to `UID 0` on the host kernel. If a container escape occurs—or if an attacker compromises `dockerd`—they gain host `root` privileges.

Linux **user namespaces** (`user_namespaces(7)`) allow a process to have `UID 0` (`root`) inside its own namespace while mapping to an unprivileged `UID` (such as `1000` or `100000`) on the host. Docker leverages this in two distinct security models.

---

## Rootless Docker vs. `userns-remap`

These two models are **not** interchangeable:

| Aspect | Traditional Rootful | `userns-remap` (Rootful Daemon) | Rootless Docker |
| :--- | :--- | :--- | :--- |
| **`dockerd` host user** | `root` (`UID 0`) | `root` (`UID 0`) | Unprivileged user (e.g., `UID 1000`) |
| **Container `UID 0` on host** | `UID 0` (`root`) | Subordinate UID (e.g., `100000`) | User's UID (`1000`) or subordinate UID |
| **Protects against container escape?** | No | **Yes** | **Yes** |
| **Protects against daemon compromise?** | No | **No** (`dockerd` is still `root`) | **Yes** (`dockerd` runs unprivileged) |
| **Network stack** | Native `veth` + bridge | Native `veth` + bridge | Userspace (`rootlesskit` + `slirp4netns` / `pasta`) |

---

## How User Namespace Mappings Work

Every Linux process exposes its UID and GID mappings in `/proc/<pid>/uid_map` and `/proc/<pid>/gid_map` in the format:

```text
<container_id_start>   <host_id_start>   <range_length>
```

For example:

```text
0       100000      65536
```

This means container `UID 0` (`root`) maps to host `UID 100000`, container `UID 1` maps to host `UID 100001`, and so on for 65,536 IDs. The allowed subordinate ID ranges for each host user are configured in `/etc/subuid` and `/etc/subgid`.

