## Building and Running Custom Images

Once you know the core instructions, you can package scripts or applications into custom images, parameterize builds with `ARG`, and override runtime defaults when launching containers.

---

## 1. Packaging an Entrypoint Script

When packaging a custom script:

1. Copy the script into the image (for example, `/usr/local/bin/start.sh`).
2. Ensure it has executable permissions (`RUN chmod +x /usr/local/bin/start.sh`).
3. Set `ENTRYPOINT ["/usr/local/bin/start.sh"]` and default `CMD` arguments.

---

## 2. Build-Time Arguments (`ARG`) vs. Runtime `ENV`

- **`ARG NAME=default`**: Exists **only during `docker build`**. You override it with `--build-arg NAME=value`.
- **`ENV NAME=$NAME`**: Persists into the built image and running containers.

```dockerfile
FROM alpine:3.18.5
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION
```

Building with `docker build --build-arg APP_VERSION=2.1.0 -t df-args:2.1 .` bakes `APP_VERSION=2.1.0` into the image's runtime environment.

---

## 3. Overriding Defaults at Runtime

Values set with `ENV` or `CMD` in the Dockerfile are defaults—you can override them per container with `docker run -e ...` or trailing command arguments without rebuilding the image.

---

## Lab Tasks

### Task 1: Build custom application image (`dkr-build-custom-application-image`)

1. Start the lab:

   ```bash
   tld start dkr-build-custom-application-image
   ```

2. `$HOME/df-labs/app/start.sh` is already provided. Write a `Dockerfile` in `$HOME/df-labs/app` from `alpine:3.18.5` that:
   - Copies `start.sh` to `/usr/local/bin/start.sh`
   - Makes `/usr/local/bin/start.sh` executable
   - Sets `ENTRYPOINT ["/usr/local/bin/start.sh"]` and `CMD ["prod"]`
3. Build the image as `df-custom-app:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Build image with build arguments (`dkr-build-image-with-build-arguments`)

1. Start the lab:

   ```bash
   tld start dkr-build-image-with-build-arguments
   ```

2. In `$HOME/df-labs/buildargs`, write a `Dockerfile` from `alpine:3.18.5` that declares `ARG APP_VERSION=dev` and sets `ENV APP_VERSION=$APP_VERSION`.
3. Build the image as `df-args:2.1` using `--build-arg APP_VERSION=2.1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Run application from custom image (`dkr-run-application-from-custom-image`)

1. Start the lab:

   ```bash
   tld start dkr-run-application-from-custom-image
   ```

2. A custom image `df-run-app:1.0` is available locally (with default `ENV SERVICE_NAME=billing`).
3. Start a detached container named `df-billing-svc` from `df-run-app:1.0`, overriding `SERVICE_NAME=billing-v2` with `-e` and adding label `env=staging` with `-l`.
4. Validate your solution:

   ```bash
   tld check
   ```

