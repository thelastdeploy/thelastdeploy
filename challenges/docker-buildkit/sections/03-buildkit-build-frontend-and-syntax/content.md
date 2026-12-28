# BuildKit Build Frontend and Syntax

Unlike the legacy builder—where `Dockerfile` syntax was hardcoded into the Docker daemon—BuildKit decouples the **build frontend** from the BuildKit core. This lets you opt into newer `Dockerfile` features without upgrading `dockerd`.

---

## The `# syntax=` Parser Directive

Placing a `# syntax=` directive on the **very first line** of a `Dockerfile` tells BuildKit which frontend image to use:

```dockerfile
# syntax=docker/dockerfile:1
FROM alpine:3.18.5
RUN <<EOF
echo "line 1" > /etc/demo.conf
echo "line 2" >> /etc/demo.conf
EOF
```

- `docker/dockerfile:1` tracks the latest stable v1.x release of the official Dockerfile frontend.
- Parser directives must appear **before any comments, empty lines, or `FROM` instructions**.

---

## BuildKit-Specific Dockerfile Features

With BuildKit's `docker/dockerfile:1` frontend, you gain access to features not available in the legacy builder:

1. **Here-Documents (`RUN <<EOF` / `COPY <<EOF`):**
   Write multi-line scripts or inline configuration files cleanly without chaining `&&` or `echo -e`:
   ```dockerfile
   COPY <<EOF /etc/app.conf
   mode=production
   port=8080
   EOF
   ```
2. **Ephemeral `RUN --mount` flags:**
   Mount caches, secrets, SSH sockets, bind mounts, or tmpfs directly for the duration of a single `RUN` step (covered in detail in Sections 05 and 06).
3. **`COPY --chmod` and `--link`:**
   Set file permissions inline without an extra `RUN chmod` layer:
   ```dockerfile
   COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
   ```

---

## Controlling Build Progress Output

BuildKit supports multiple `--progress` output modes:

| Flag | Behavior | Best For |
| :--- | :--- | :--- |
| `--progress=auto` | Uses `tty` when interactive, `plain` otherwise | Default local usage |
| `--progress=tty` | Live collapsible terminal UI with step timers | Interactive debugging |
| `--progress=plain` | Full uncollapsed step logs, `RUN` stdout/stderr, cache hits/misses | CI logs and build analysis |

---

## Lab Tasks

### Task 1: Use BuildKit Dockerfile Syntax Directive (`dkr-use-buildkit-dockerfile-syntax-directive`)

1. Start the lab:
   ```bash
   tld start dkr-use-buildkit-dockerfile-syntax-directive
   ```
2. Add the `# syntax=docker/dockerfile:1` directive to the top of `$HOME/bk-labs/syntax-dir/Dockerfile`, add a multi-line `COPY <<EOF` configuration file at `/etc/service.conf`, and build `bk-syntax:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Use BuildKit-Specific Dockerfile Instructions (`dkr-use-buildkit-specific-dockerfile-instructions`)

1. Start the lab:
   ```bash
   tld start dkr-use-buildkit-specific-dockerfile-instructions
   ```
2. Update `$HOME/bk-labs/bk-instr/Dockerfile` to use `COPY --chmod=0755` for `run.sh` and a `RUN <<EOF` heredoc block, then build `bk-instr:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Inspect BuildKit Build Progress Output (`dkr-inspect-buildkit-build-progress-output`)

1. Start the lab:
   ```bash
   tld start dkr-inspect-buildkit-build-progress-output
   ```
2. Build `$HOME/bk-labs/progress-out` as `bk-progress:1.0` using `--no-cache` and `--progress=plain`, saving the output to `$HOME/bk-labs/progress-out/plain-build.log`.
3. Validate your solution:
   ```bash
   tld check
   ```

