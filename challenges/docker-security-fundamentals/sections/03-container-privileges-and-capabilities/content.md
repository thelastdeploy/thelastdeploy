# Container Privileges and Capabilities

Linux divides traditional `root` power into discrete **capabilities** (such as `CAP_NET_BIND_SERVICE`, `CAP_CHOWN`, `CAP_NET_RAW`, and `CAP_SYS_ADMIN`). By default, Docker grants a restricted set of ~14 capabilities and drops dangerous ones like `CAP_SYS_ADMIN` and `CAP_SYS_MODULE`.

---

## Least-Privilege Capability Pattern

Even Docker's default capability set includes permissions most applications never need (like `CAP_NET_RAW` for raw sockets or `CAP_MKNOD`). The hardened standard pattern is:

```bash
# Drop ALL capabilities, then add back only what is strictly required
docker run -d --name hardened-web \
  --cap-drop=ALL \
  --cap-add=NET_BIND_SERVICE \
  nginx:alpine
```

You can inspect a container's effective capability bitmask inside `/proc/self/status` (`CapEff`, `CapPrm`, `CapBnd`):

```bash
docker run --rm --cap-drop=ALL alpine:3.18.5 grep CapEff /proc/self/status
# CapEff: 0000000000000000
```

---

## Why `--privileged` Disables Container Isolation

Running `docker run --privileged` grants **all** Linux capabilities, disables seccomp and AppArmor, and exposes all host `/dev` devices—effectively giving the container full root control over the host kernel. Never use `--privileged` for normal application workloads.

---

## Lab Tasks

### Task 1: Inspect Container Linux Capabilities (`dkr-inspect-container-linux-capabilities`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-container-linux-capabilities
   ```
2. Inspect `CapEff` inside a default `alpine:3.18.5` container vs. a `--cap-drop=ALL` container and save both `CapEff` lines to `$HOME/sec-labs/caps-inspect/cap-compare.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Drop Unnecessary Container Capabilities (`dkr-drop-unnecessary-container-capabilities`)

1. Start the lab:
   ```bash
   tld start dkr-drop-unnecessary-container-capabilities
   ```
2. Run a container named `sec-no-caps` from `alpine:3.18.5` with `--cap-drop=ALL` (`sleep infinity`) and verify `CapEff` is `0000000000000000`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Add Specific Container Capability (`dkr-add-specific-container-capability`)

1. Start the lab:
   ```bash
   tld start dkr-add-specific-container-capability
   ```
2. Run a container named `sec-net-bind` from `alpine:3.18.5` with `--cap-drop=ALL --cap-add=NET_BIND_SERVICE` (`sleep infinity`) and verify `HostConfig.CapDrop` and `HostConfig.CapAdd`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Investigate Privileged Container Risks (`dkr-investigate-privileged-container-risks`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-privileged-container-risks
   ```
2. Inspect the running `sec-priv-demo` and `sec-std-demo` containers to identify which one has `HostConfig.Privileged=true`, and record its name in `$HOME/sec-labs/priv-risks/privileged-container.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

