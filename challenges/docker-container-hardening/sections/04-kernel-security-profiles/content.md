# Kernel Security Profiles

Linux kernel security modules add syscall-level and mandatory access control (MAC) boundaries around containers:

- **Seccomp:** Filters system calls (`Seccomp: 2` in `/proc/self/status`). Enabled by default on modern Docker.
- **AppArmor:** Path-based MAC on Debian/Ubuntu hosts (`docker-default` profile). Requires kernel AppArmor support (`apparmor` in `docker info SecurityOptions`).
- **SELinux:** Label-based MAC on RHEL/Fedora hosts (`--security-opt label=...`). Requires SELinux enabled on the host kernel.

> [!NOTE]
> AppArmor and SELinux availability depends on the host kernel and Linux distribution. Never disable or alter the host's global security policy; instead, inspect `docker info --format '{{.SecurityOptions}}'` to see which profiles are active.

---

## Lab Tasks

### Task 1: Inspect Default Seccomp Profile (`dkr-inspect-default-seccomp-profile`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-default-seccomp-profile
   ```
2. Inspect `Seccomp:` inside a default `alpine:3.18.5` container and record `Seccomp: 2` into `$HOME/hrd-labs/seccomp-def/seccomp.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Run Container with Custom Seccomp Profile (`dkr-run-container-with-custom-seccomp-profile`)

1. Start the lab:
   ```bash
   tld start dkr-run-container-with-custom-seccomp-profile
   ```
2. Launch `hrd-seccomp-app` using `$HOME/hrd-labs/seccomp-custom/deny-chmod.json` (`--security-opt seccomp=...`) and verify `chmod` is blocked inside the container.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure AppArmor Container Profile (`dkr-configure-apparmor-container-profile`)

1. Start the lab:
   ```bash
   tld start dkr-configure-apparmor-container-profile
   ```
2. Check whether `apparmor` is listed in `docker info --format '{{.SecurityOptions}}'`. If supported, launch `hrd-aa-app` with `--security-opt apparmor=docker-default`; if unavailable on the host kernel, record `apparmor=unsupported` in `$HOME/hrd-labs/apparmor/status.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Inspect SELinux Container Labels (`dkr-inspect-selinux-container-labels`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-selinux-container-labels
   ```
2. Check `docker info --format '{{.SecurityOptions}}'` and `MountLabel`/`ProcessLabel` on `hrd-selinux-demo`, recording the SELinux availability status in `$HOME/hrd-labs/selinux/selinux-status.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

