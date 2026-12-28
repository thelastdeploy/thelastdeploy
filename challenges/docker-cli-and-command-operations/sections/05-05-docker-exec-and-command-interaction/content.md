## Docker Exec and Command Interaction

`docker exec` runs a new process inside an already-running container's namespaces—making it essential for debugging, inspecting files, and managing processes without restarting the workload.

---

## 1. Non-Interactive `docker exec`

To run a single command and exit immediately:

```bash
docker exec my-container cat /etc/os-release
```

When you need shell features like redirection (`>`), pipes (`|`), or `&&`, wrap the command in `sh -c '...'` so the redirection happens **inside** the container rather than on your host:

```bash
docker exec my-container sh -c 'echo "ok" > /tmp/status.txt'
```

---

## 2. Interactive Shell Sessions (`-it`)

Combining `-i` (`--interactive`, keeps `stdin` open) and `-t` (`--tty`, allocates a pseudo-terminal) gives you an interactive shell inside the container:

```bash
docker exec -it my-container sh
```

Use `sh` for minimal images like `alpine` (which do not include `bash`). Type `exit` to leave the container shell without stopping the container's PID 1 process.

---

## 3. Inspecting and Managing Container Processes

You can inspect processes inside the container with `docker exec <name> ps -ef` or from the host with `docker top <name>`:

```bash
docker exec my-container ps -ef
docker exec my-container pkill -f "sleep 500"
```

---

## Lab Tasks

### Task 1: Execute commands in running containers (`dkr-execute-commands-in-running-containers`)

1. Start the lab:

   ```bash
   tld start dkr-execute-commands-in-running-containers
   ```

2. A container named `cli-exec-target` is running. Using `docker exec`, create `/tmp/status.txt` **inside** `cli-exec-target` containing `exec-verified`.
3. Verify the file contents inside the container from the host.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Run interactive container sessions (`dkr-run-interactive-container-sessions`)

1. Start the lab:

   ```bash
   tld start dkr-run-interactive-container-sessions
   ```

2. Start an interactive shell inside `cli-interactive-box`.
3. Inside the container:
   - Write `interactive-ok` to `/opt/session_note.txt`
   - Write the output of `whoami` to `/opt/whoami.txt`
4. Exit the shell and validate your solution:

   ```bash
   tld check
   ```

### Task 3: Manage container processes with exec (`dkr-manage-container-processes-with-exec`)

1. Start the lab:

   ```bash
   tld start dkr-manage-container-processes-with-exec
   ```

2. A container named `cli-proc-box` is running `sleep 1000` as PID 1, plus an extra background `sleep 500` process.
3. Inspect the processes inside `cli-proc-box`, terminate only the `sleep 500` process, and keep `cli-proc-box` running.
4. Record the command of PID 1 inside `cli-proc-box` to `$HOME/docker-cli/pid1.txt`.
5. Validate your solution:

   ```bash
   tld check
   ```

