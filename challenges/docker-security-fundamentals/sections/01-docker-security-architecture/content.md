# Docker Security Architecture

Containers are not virtual machines. Every container on a Docker host shares the **same Linux kernel**, and `dockerd` typically runs as `root`. Understanding Docker's trust boundaries is the prerequisite to securing containerized workloads.

---

## Core Trust Boundaries

```text
[ Docker CLI / API Client ]
        |  (Unix socket /var/run/docker.sock or TCP)
        v
[ dockerd (root daemon) ]  --->  [ containerd / runc ]
        |
        v
[ Container Process ]  (namespaces + cgroups + capabilities + seccomp + LSM)
```

1. **Client-to-Daemon Boundary:** Anyone who can talk to `/var/run/docker.sock` can instruct `dockerd` to mount `/` from the host and run a privileged container—making Docker daemon access **root-equivalent**.
2. **Container-to-Host Boundary:** Isolation relies on kernel namespaces, cgroups, dropped Linux capabilities, `no-new-privileges`, seccomp syscall filtering, and LSMs (AppArmor/SELinux).
3. **Image-to-Runtime Boundary:** Running containers as non-root (`USER`) with read-only root filesystems limits what an attacker can modify if an application is compromised.

---

## Defense-in-Depth Layers

| Layer | Control | Goal |
| :--- | :--- | :--- |
| **Daemon access** | Restrict `/var/run/docker.sock` & `docker` group | Prevent unauthorized host root escalation |
| **User identity** | Non-root `USER` in image / `--user` | Limit blast radius inside container |
| **Capabilities** | `--cap-drop=ALL` + minimal `--cap-add` | Remove unnecessary kernel privileges |
| **Syscall & LSM** | Seccomp + AppArmor + `no-new-privileges` | Block dangerous syscalls and privilege escalation |
| **Filesystem & devices** | `--read-only`, `--tmpfs`, no `--privileged` | Prevent runtime binary tampering and device abuse |

