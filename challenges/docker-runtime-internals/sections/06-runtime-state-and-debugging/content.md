# Runtime State and Debugging

Docker Engine stores per-container runtime metadata under `/var/lib/docker/containers/<id>/` and exposes it via `docker inspect`—including `GraphDriver` (Overlay2 `MergedDir`/`UpperDir`), `NetworkSettings.SandboxKey` (the network namespace path under `/var/run/docker/netns/`), and `State`.

Correlating those paths with `docker events` lets you trace initialization and teardown issues across `dockerd`, `containerd`, and `runc`.

---

## Lab Tasks

### Task 1: Inspect Container Runtime Metadata (`dkr-inspect-container-runtime-metadata`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-runtime-metadata
   ```
2. Extract `GraphDriver.Name`, `NetworkSettings.SandboxKey`, and `State.Pid` for `rti-meta-ctr` into `$HOME/rti-labs/meta/metadata.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Correlate Container Events with Runtime State (`dkr-correlate-container-events-with-runtime-state`)

1. Start the lab:
   ```bash
   tld start dkr-correlate-container-events-with-runtime-state
   ```
2. Stop `rti-corr-ctr`, capture its `die` event exitCode (`docker events --since 2m --until 0s --filter container=rti-corr-ctr --filter event=die`) and `State.ExitCode`, and record both in `$HOME/rti-labs/corr-ev/correlated.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Debug Container Runtime Initialization (`dkr-debug-container-runtime-initialization`)

1. Start the lab:
   ```bash
   tld start dkr-debug-container-runtime-initialization
   ```
2. Diagnose why `rti-init-broken` failed to start (non-executable script without `chmod +x` or missing shebang), fix the script/image in `$HOME/rti-labs/init-dbg`, and run `rti-init-fixed` cleanly.
3. Validate your solution:
   ```bash
   tld check
   ```

