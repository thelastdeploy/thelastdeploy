# Namespace Creation and Process Isolation

The Linux `unshare(1)` command calls `unshare(2)` to create new namespaces for a child process without needing Docker at all:

```bash
# Run a command in a new UTS (hostname) + PID namespace
unshare --uts --pid --fork --mount-proc sh -c 'hostname isolated-box && hostname && ps -o pid,comm'
```

- `--pid --fork`: Allocates a new PID namespace and forks a child that becomes **PID 1** inside it.
- `--mount-proc`: Mounts a private `/proc` so `ps` shows only processes inside the new PID namespace.
- `--uts`: Isolates `hostname` changes so the host's hostname is untouched.

---

## Lab Tasks

- [Create Isolated Process Namespace](lab:dkr-create-isolated-process-namespace)
- [Experiment with unshare Command](lab:dkr-experiment-with-unshare-command)
- [Inspect Namespace Entry Process](lab:dkr-inspect-namespace-entry-process)
- [Compare Namespace Isolation Behavior](lab:dkr-compare-namespace-isolation-behavior)
