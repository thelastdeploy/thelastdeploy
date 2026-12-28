# Security Profiles and Isolation

Beyond Linux capabilities, Docker uses kernel-level syscall filtering (**Seccomp**), Mandatory Access Control (**AppArmor** / SELinux), and **`no-new-privileges`** to restrict what a container can ask the Linux kernel to do.

---

## Seccomp Syscall Filtering

Docker's default Seccomp profile blocks ~44 dangerous syscalls (such as `kexec_load`, `reboot`, `ptrace` on older kernels, and `mount`) out of 300+ Linux syscalls.

You can pass a custom Seccomp JSON profile using `--security-opt`:

```bash
docker run --rm --security-opt seccomp=./custom-seccomp.json alpine:3.18.5 echo ok
```

> [!WARNING]
> Never pass `--security-opt seccomp=unconfined` in production unless you have a verified debugging need—it disables all syscall filtering.

---

## AppArmor and `no-new-privileges`

- **AppArmor:** On Ubuntu/Debian hosts with AppArmor enabled, Docker applies the `docker-default` profile to every container (`docker inspect --format '{{.AppArmorProfile}}' <container>`). In nested/DinD or non-AppArmor kernels, this may report `unconfined` or empty.
- **`no-new-privileges`:** Prevents processes inside a container from gaining additional privileges via `setuid`/`setgid` binaries or file capabilities:
  ```bash
  docker run -d --name app --security-opt no-new-privileges:true alpine:3.18.5 sleep infinity
  ```

---

## Lab Tasks

### Task 1: Inspect Container Seccomp Profile (`dkr-inspect-container-seccomp-profile`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-seccomp-profile
   ```
2. Inspect `Seccomp` status inside a default `alpine:3.18.5` container (`/proc/self/status`) vs. `--security-opt seccomp=unconfined` and record both `Seccomp:` values to `$HOME/sec-labs/seccomp-inspect/seccomp-compare.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Custom Seccomp Profile (`dkr-configure-custom-seccomp-profile`)

1. Start the lab:
   ```bash
   tld start dkr-configure-custom-seccomp-profile
   ```
2. Run a container named `sec-custom-seccomp` using the prepared `$HOME/sec-labs/custom-seccomp/seccomp-deny-mkdir.json` profile (`--security-opt seccomp=...`) and verify `mkdir` is blocked inside it.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect AppArmor Container Profile (`dkr-inspect-apparmor-container-profile`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-apparmor-container-profile
   ```
2. Inspect `AppArmorProfile` on `sec-aa-demo` using `docker inspect` and record the observed profile to `$HOME/sec-labs/apparmor/apparmor-status.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Configure Container Security Options (`dkr-configure-container-security-options`)

1. Start the lab:
   ```bash
   tld start dkr-configure-container-security-options
   ```
2. Start a container named `sec-opts-hardened` from `alpine:3.18.5` with `--security-opt no-new-privileges:true` and `--cap-drop=ALL` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

