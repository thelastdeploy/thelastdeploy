# runc and OCI Runtime Execution

`runc` is a standalone, single-binary OCI runtime CLI. You can run containers directly with `runc`—without `dockerd` or `containerd`—using a disposable OCI bundle directory (`config.json` + `rootfs/`).

---

## Running a Disposable `runc` Container

```bash
# 1. Export a rootfs from an Alpine container
mkdir -p mybundle/rootfs
CID=$(docker create alpine:3.18.5)
docker export "$CID" | tar -xf - -C mybundle/rootfs
docker rm "$CID"

# 2. Generate config.json and set non-interactive command
cd mybundle && runc spec

# 3. Run or create/start/state/delete
runc run my-runc-ctr
```

> [!NOTE]
> When running `runc` non-interactively (for example, in scripts or backgrounded), set `.process.terminal = false` in `config.json`.

---

## Lab Tasks

### Task 1: Inspect runc Runtime Version (`dkr-inspect-runc-runtime-version`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-runc-runtime-version
   ```
2. Run `runc --version` and save its output to `$HOME/cr-labs/runc-ver/runc-version.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Create Disposable runc Bundle (`dkr-create-disposable-runc-bundle`)

1. Start the lab:
   ```bash
   tld start dkr-create-disposable-runc-bundle
   ```
2. Populate `$HOME/cr-labs/runc-bundle/rootfs` from `alpine:3.18.5` and generate `config.json` with `runc spec`, setting `process.terminal = false` and `process.args = ["/bin/echo", "bundle-ok"]`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Execute Container Through runc (`dkr-execute-container-through-runc`)

1. Start the lab:
   ```bash
   tld start dkr-execute-container-through-runc
   ```
2. Execute the prepared OCI bundle at `$HOME/cr-labs/runc-exec` using `runc run cr-runc-demo` and capture its stdout (`runc-exec-ok`) to `$HOME/cr-labs/runc-exec/output.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Inspect runc Container State (`dkr-inspect-runc-container-state`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-runc-container-state
   ```
2. Create a `runc` container `cr-runc-state` (`runc create --bundle ...`), inspect `runc state cr-runc-state` saving it to `state.json`, then delete `cr-runc-state` cleanly (`runc delete -f cr-runc-state`).
3. Validate your solution:
   ```bash
   tld check
   ```

