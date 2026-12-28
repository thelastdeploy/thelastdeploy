# Docker Logging Architecture

Docker separates **container application logs** from **Docker daemon logs**:

- **Container logs** are everything a container's main process (`PID 1`) writes to `stdout` and `stderr`.
- **Daemon logs** are `dockerd` and `containerd` operational messages (typically managed by `journald` or `/var/log/dockerd.log` on the host).

---

## How Docker Captures Container Logs

```text
[ Container PID 1 ] --(stdout/stderr)--> [ containerd-shim ] --> [ dockerd Logging Driver ]
                                                                          |
                                           +------------------------------+------------------------------+
                                           v                              v                              v
                                    [ json-file ]                    [ local ]                 [ syslog / fluentd / gelf ]
```

1. Container processes write to `stdout` (fd 1) and `stderr` (fd 2).
2. `containerd-shim` reads those streams over pipes and forwards each line to `dockerd`'s configured **logging driver**.
3. The logging driver formats, buffers, and writes or ships the log entries—either locally to disk (`json-file`, `local`), nowhere (`none`), or to a remote collector (`syslog`, `fluentd`, `gelf`, `awslogs`, `gcplogs`, `splunk`).

> [!NOTE]
> `docker logs <container>` only works when the active logging driver supports local reading—such as `json-file`, `local`, or `journald` (or when Docker's dual-logging cache is enabled on CE).

