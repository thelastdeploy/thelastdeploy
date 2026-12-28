# containerd Daemon and Client Architecture

`containerd` runs as a background gRPC daemon listening on `/run/containerd/containerd.sock`. Every `ctr` command communicates over this Unix socket.

---

## containerd Namespaces

`containerd` partitions all images, containers, snapshots, and tasks by **namespace** (`-n <namespace>`):

- **`moby`**: Used exclusively by Docker Engine (`dockerd`) for running containers.
- **`k8s.io`**: Used by Kubernetes (`kubelet` via CRI).
- **`default`**: `ctr`'s default namespace when `-n` is omitted.

```bash
# List all active containerd namespaces
ctr namespaces ls

# List Docker-managed containers inside the moby namespace
ctr -n moby containers ls
```

---

## Lab Tasks

### Task 1: Inspect containerd Daemon Status (`dkr-inspect-containerd-daemon-status`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-containerd-daemon-status
   ```
2. Check `ctr version` and `/run/containerd/containerd.sock`, saving the `Server:` version output to `$HOME/cr-labs/ctrd-status/version.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Explore containerd Client Commands (`dkr-explore-containerd-client-commands`)

1. Start the lab:
   ```bash
   tld start dkr-explore-containerd-client-commands
   ```
2. Query `ctr namespaces ls` and `ctr plugins ls` to explore `containerd`'s administrative CLI, saving `ctr namespaces ls -q` to `$HOME/cr-labs/ctr-cmds/namespaces.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect containerd Namespace Isolation (`dkr-inspect-containerd-namespace-isolation`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-containerd-namespace-isolation
   ```
2. Verify that `cr-ns-demo` (started via `docker run`) appears in `ctr -n moby containers ls` but **not** in `ctr -n default containers ls`, recording `moby=present` and `default=absent` in `$HOME/cr-labs/ns-iso/isolation.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

