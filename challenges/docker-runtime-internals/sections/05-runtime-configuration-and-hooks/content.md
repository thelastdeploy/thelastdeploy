# Runtime Configuration and Hooks

Before `runc` spawns a container, `dockerd` and `containerd` translate `Config` + `HostConfig` into an **OCI runtime bundle** (`config.json` + `rootfs/`).

---

## `ENTRYPOINT` and `CMD` Resolution

- **Exec form** (`["/bin/sh", "-c", "..."]` or `["/app"]`): Executed directly as `PID 1` without a wrapping shell.
- **Shell form** (`ENTRYPOINT echo hi`): Wrapped as `/bin/sh -c "echo hi"`, which makes `/bin/sh` `PID 1` and ignores `CMD` arguments.
- **Combined:** `ENTRYPOINT ["echo"]` + `CMD ["hello"]` resolves to `argv = ["echo", "hello"]`.

---

## OCI Runtime Hooks (`hooks` in `config.json`)

An OCI `config.json` supports lifecycle hooks (`prestart`, `createRuntime`, `poststart`, `poststop`) that run binaries on the host at specific container lifecycle stages (for example, `nvidia-container-runtime` injects GPU devices via a `prestart` hook).

---

## Lab Tasks

### Task 1: Inspect Container Runtime Configuration (`dkr-inspect-container-runtime-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-runtime-configuration
   ```
2. Export `HostConfig` JSON (`docker inspect --format '{{json .HostConfig}}' rti-cfg-demo`) to `$HOME/rti-labs/rt-cfg/hostconfig.json` and record `Runtime` and `CgroupnsMode` in `summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Examine Container Entrypoint Execution (`dkr-examine-container-entrypoint-execution`)

1. Start the lab:
   ```bash
   tld start dkr-examine-container-entrypoint-execution
   ```
2. Compare `Config.Entrypoint` and `Config.Cmd` on `rti-exec-form` vs. `rti-shell-form` and record their `PID 1` command names (`ps -o comm= -p 1`) in `$HOME/rti-labs/ep-exec/pid1-comms.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Runtime Hook Execution (`dkr-investigate-runtime-hook-execution`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-runtime-hook-execution
   ```
2. Inspect the isolated OCI `config.json` bundle in `$HOME/rti-labs/hooks/config.json` using `jq` to extract the `prestart` / `createRuntime` hook path and args into `hook-report.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

