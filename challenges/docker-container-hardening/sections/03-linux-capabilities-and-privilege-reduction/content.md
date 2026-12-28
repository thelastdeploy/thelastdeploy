# Linux Capabilities and Privilege Reduction

Hardening container privileges follows a simple rule: **start from zero (`--cap-drop=ALL`), add only what is proven necessary, and never run `--privileged`**.

---

## Capability Hardening Workflow

```bash
# Drop all capabilities and add only NET_BIND_SERVICE for low-port binding
docker run -d --name web-hardened \
  --cap-drop=ALL \
  --cap-add=NET_BIND_SERVICE \
  nginx:alpine
```

- Removing `CAP_NET_RAW` blocks raw packet crafting and ARP/ICMP spoofing from inside compromised containers.
- Removing `CAP_DAC_OVERRIDE` and `CAP_CHOWN` limits filesystem permission bypasses.
- Replacing `--privileged` with explicit capabilities avoids exposing all host devices and disabling Seccomp/AppArmor.

---

## Lab Tasks

### Task 1: Inspect Linux Capabilities (`dkr-harden-inspect-linux-capabilities`)

1. Start the lab:
   ```bash
   tld start dkr-harden-inspect-linux-capabilities
   ```
2. Inspect `CapEff` and `CapBnd` inside `hrd-cap-target` (`/proc/self/status`) and save them to `$HOME/hrd-labs/caps/cap-status.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Drop All Container Capabilities (`dkr-harden-drop-all-capabilities`)

1. Start the lab:
   ```bash
   tld start dkr-harden-drop-all-capabilities
   ```
2. Start `hrd-cap-zero` from `alpine:3.18.5` with `--cap-drop=ALL` and `--security-opt no-new-privileges:true` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Grant Minimal Container Capability (`dkr-harden-grant-minimal-capability`)

1. Start the lab:
   ```bash
   tld start dkr-harden-grant-minimal-capability
   ```
2. Start `hrd-cap-net` from `alpine:3.18.5` with `--cap-drop=ALL --cap-add=NET_BIND_SERVICE` (`sleep infinity`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Disable Privileged Container Mode (`dkr-disable-privileged-container-mode`)

1. Start the lab:
   ```bash
   tld start dkr-disable-privileged-container-mode
   ```
2. Replace the running `--privileged` container `hrd-unpriv-fix` with a non-privileged (`--cap-drop=ALL`, `--security-opt no-new-privileges:true`) container of the same name.
3. Validate your solution:
   ```bash
   tld check
   ```

