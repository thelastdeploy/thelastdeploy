## Dockerfile Instructions

Four core instructions form the backbone of almost every Dockerfile: `FROM`, `RUN`, `COPY`, and `ENTRYPOINT`/`CMD`.

---

## 1. `FROM` and `RUN`

- **`FROM <image>:<tag>`**: Sets the base image for subsequent instructions. Always pin an explicit tag (such as `alpine:3.18.5`) rather than `latest` for reproducible builds.
- **`RUN <command>`**: Executes a shell command at **build time** and commits the filesystem changes as a new layer.

```dockerfile
FROM alpine:3.18.5
RUN mkdir -p /opt/app && echo "ready" > /opt/app/status.txt
```

---

## 2. `COPY`

`COPY <src> <dest>` copies files or directories from the local build context into the image filesystem:

```dockerfile
COPY app.conf /etc/app/app.conf
```

Prefer `COPY` over `ADD` for local files—`COPY` is explicit and does not auto-extract archives or fetch remote URLs.

---

## 3. `ENTRYPOINT` vs. `CMD`

Both define what runs when a container starts, and they work together:

- **`ENTRYPOINT ["executable"]`**: Sets the main executable that always runs.
- **`CMD ["arg1"]`**: Provides default arguments to `ENTRYPOINT` (or the full default command if `ENTRYPOINT` is not set).

```dockerfile
FROM alpine:3.18.5
ENTRYPOINT ["echo"]
CMD ["default-msg"]
```

- `docker run --rm my-img` runs `echo default-msg`.
- `docker run --rm my-img custom-msg` overrides `CMD` and runs `echo custom-msg`.

Always prefer the JSON **exec form** (`["echo", "hello"]`) over shell form so signals like `SIGTERM` reach PID 1 directly.

---

## Lab Tasks

### Task 1: Write your first Dockerfile (`dkr-write-your-first-dockerfile`)

1. Start the lab:

   ```bash
   tld start dkr-write-your-first-dockerfile
   ```

2. In `$HOME/df-labs/first`, create a `Dockerfile` using `FROM alpine:3.18.5` and `CMD ["echo", "hello-dockerfile"]`.
3. Build the image tagged as `df-first:1.0` and verify running a container from `df-first:1.0` outputs `hello-dockerfile`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Use RUN in Dockerfile (`dkr-use-run-in-dockerfile`)

1. Start the lab:

   ```bash
   tld start dkr-use-run-in-dockerfile
   ```

2. In `$HOME/df-labs/run`, create a `Dockerfile` from `alpine:3.18.5` that uses `RUN` to create `/opt/app/status.txt` containing `ready`.
3. Build the image as `df-run:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Copy files into image (`dkr-copy-files-into-image`)

1. Start the lab:

   ```bash
   tld start dkr-copy-files-into-image
   ```

2. `$HOME/df-labs/copy/app.conf` already exists. Write a `Dockerfile` in `$HOME/df-labs/copy` from `alpine:3.18.5` that copies `app.conf` to `/etc/app/app.conf`.
3. Build the image as `df-copy:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Configure image ENTRYPOINT and CMD (`dkr-configure-image-entrypoint-and-command`)

1. Start the lab:

   ```bash
   tld start dkr-configure-image-entrypoint-and-command
   ```

2. In `$HOME/df-labs/entry`, write a `Dockerfile` from `alpine:3.18.5` with `ENTRYPOINT ["echo"]` and `CMD ["default-msg"]`.
3. Build the image as `df-entry:1.0` and test both default and overridden arguments.
4. Validate your solution:

   ```bash
   tld check
   ```

