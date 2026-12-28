# OCI Runtime Specification

An **OCI Runtime Bundle** is a directory containing two items:

1. `config.json`: The machine-readable runtime specification describing the process, mounts, root filesystem, Linux namespaces, cgroups, and capabilities.
2. `rootfs/`: The unpacked container root filesystem.

You can generate a default OCI `config.json` template using `runc spec` (without starting any container).

---

## Key Sections of `config.json`

| JSON Key | Purpose |
| :--- | :--- |
| `ociVersion` | Spec version (e.g., `1.0.2` or `1.1.0`) |
| `root` | `path` (`rootfs`) and `readonly` boolean |
| `process` | `args`, `env`, `cwd`, `user` (`uid`, `gid`), `capabilities`, `noNewPrivileges` |
| `mounts` | Filesystems mounted into the container (`/proc`, `/sys`, `/dev`, bind mounts) |
| `linux` | `namespaces` (`pid`, `network`, `ipc`, `uts`, `mount`), `resources` (cgroups), `seccomp` |

---

## Lab Tasks

### Task 1: Examine OCI Runtime `config.json` (`dkr-examine-oci-runtime-config-json`)

1. Start the lab:
   ```bash
   tld start dkr-examine-oci-runtime-config-json
   ```
2. Generate a fresh OCI spec in `$HOME/oci-labs/rt-spec` using `runc spec` and record `ociVersion` and `root.path` in `spec-summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect OCI Process Configuration (`dkr-inspect-oci-process-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-oci-process-configuration
   ```
2. Update `$HOME/oci-labs/proc-cfg/config.json` to set `process.user.uid = 10001`, `process.user.gid = 10001`, `process.noNewPrivileges = true`, and `process.args = ["/bin/sh", "-c", "id"]`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Examine OCI Mount Definitions (`dkr-examine-oci-mount-definitions`)

1. Start the lab:
   ```bash
   tld start dkr-examine-oci-mount-definitions
   ```
2. Inspect `.mounts` in `$HOME/oci-labs/mounts/config.json` with `jq` and list each `<destination>:<type>` into `mounts.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Map OCI Linux Runtime Settings (`dkr-map-oci-linux-runtime-settings`)

1. Start the lab:
   ```bash
   tld start dkr-map-oci-linux-runtime-settings
   ```
2. Inspect `.linux.namespaces` in `$HOME/oci-labs/linux-rt/config.json` and list all configured namespace `type` values into `namespaces.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

