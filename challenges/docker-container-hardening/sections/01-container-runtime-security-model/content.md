# Container Runtime Security Model

Unlike virtual machines—which virtualize hardware and run an independent guest kernel—Docker containers are **isolated Linux processes sharing the host kernel**. Because of that shared kernel, default container settings leave a larger attack surface than most production workloads actually need.

---

## Container Hardening Layers

Container hardening applies **defense in depth** to every running container:

| Hardening Layer | Key Flags | Attack Surface Reduced |
| :--- | :--- | :--- |
| **User & Group Identity** | `--user 10001:10001` | Prevents root UID inside container |
| **Immutable Rootfs** | `--read-only --tmpfs /tmp:rw,noexec,nosuid` | Blocks runtime binary tampering & persistence |
| **Capabilities** | `--cap-drop=ALL` + minimal `--cap-add` | Strips unnecessary kernel privileges |
| **Kernel Profiles** | Seccomp, AppArmor, SELinux, `no-new-privileges` | Restricts syscalls and host object access |
| **Host Isolation** | No `--privileged`, `--pid=host`, `--device`, or `/etc` mounts | Prevents host namespace/device/path escape |
| **Network & Secrets** | Internal networks, `127.0.0.1` ports, `/run/secrets` | Limits lateral movement & credential leaks |

> [!NOTE]
> Image scanning/signing (`docker-image-security-and-supply-chain`) and Rootless Docker (`docker-rootless-and-user-namespaces`) are covered in their dedicated modules. Here we focus on **per-container runtime hardening**.

