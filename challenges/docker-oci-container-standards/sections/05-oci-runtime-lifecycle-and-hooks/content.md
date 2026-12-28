# OCI Runtime Lifecycle and Hooks

The OCI Runtime Specification defines a strict **state machine** and five standard **lifecycle operations** that every compliant runtime (`runc`, `crun`, etc.) must implement:

```text
[ create ] --> (creating -> created) --[ start ]--> (running) --[ kill / exit ]--> (stopped) --[ delete ]
```

---

## Standard OCI Lifecycle Operations & Hooks

| Operation | Transition | Hook Points |
| :--- | :--- | :--- |
| `create` | Creates namespaces/cgroups, does **not** exec user command | `createRuntime`, `createContainer`, `startContainer` |
| `start` | Executes `process.args` inside the created container | `poststart` |
| `state` | Prints JSON state (`ociVersion`, `id`, `status`, `pid`, `bundle`) | — |
| `kill` | Sends signal (`SIGTERM` / `SIGKILL`) to container `PID 1` | — |
| `delete` | Cleans up namespaces, cgroups, and runtime state directory | `poststop` |

---

## Lab Tasks

### Task 1: Map OCI Runtime Lifecycle States (`dkr-map-oci-runtime-lifecycle-states`)

1. Start the lab:
   ```bash
   tld start dkr-map-oci-runtime-lifecycle-states
   ```
2. Map the OCI lifecycle operations (`create`, `start`, `kill`, `delete`) to their resulting OCI states in `$HOME/oci-labs/lifecycle-map/states.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Inspect OCI Runtime Hook Definitions (`dkr-inspect-oci-runtime-hook-definitions`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-oci-runtime-hook-definitions
   ```
2. Inspect `$HOME/oci-labs/hook-defs/config.json` and add a `poststart` hook entry calling `/usr/local/bin/notify-ready` with `timeout: 5`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Validate OCI Runtime Configuration (`dkr-validate-oci-runtime-configuration`)

1. Start the lab:
   ```bash
   tld start dkr-validate-oci-runtime-configuration
   ```
2. Write an OCI `config.json` validator script `$HOME/oci-labs/rt-validate/validate-oci.sh` checking `ociVersion`, `root.path`, `process.args`, and `linux.namespaces`, and run it on `good-config.json` and `bad-config.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

