## Image Metadata and Runtime Defaults

Dockerfiles also define runtime defaults and image metadata—where commands execute (`WORKDIR`), default environment variables (`ENV`), documented network ports (`EXPOSE`), and descriptive key-value tags (`LABEL`).

---

## 1. `WORKDIR`

`WORKDIR /usr/src/app` sets the working directory for any subsequent `RUN`, `COPY`, `CMD`, or `ENTRYPOINT` instructions—and for containers started from the image:

```dockerfile
WORKDIR /usr/src/app
```

If the directory does not exist, Docker creates it automatically. Prefer `WORKDIR` over `RUN cd ...` because `cd` in a `RUN` instruction does not persist to later instructions.

---

## 2. `ENV`

`ENV` bakes default environment variables into the image configuration (which can still be overridden at runtime with `docker run -e`):

```dockerfile
ENV APP_MODE=production
ENV APP_PORT=9090
```

---

## 3. `EXPOSE`

`EXPOSE 8080/tcp` documents which port(s) the containerized application listens on at runtime. It does **not** publish ports to the host automatically (you still need `-p` or `-P` on `docker run`), but tools, orchestrators, and `docker run -P` read this metadata.

---

## 4. `LABEL`

`LABEL` attaches arbitrary key-value metadata to the image (for ownership, version, or compliance):

```dockerfile
LABEL maintainer="platform-team" version="1.0"
```

---

## Lab Tasks

### Task 1: Configure working directory (`dkr-configure-working-directory`)

1. Start the lab:

   ```bash
   tld start dkr-configure-working-directory
   ```

2. In `$HOME/df-labs/workdir`, create a `Dockerfile` from `alpine:3.18.5` with `WORKDIR /usr/src/app` and `CMD ["pwd"]`.
3. Build the image as `df-workdir:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure image environment variables (`dkr-configure-image-environment-variables`)

1. Start the lab:

   ```bash
   tld start dkr-configure-image-environment-variables
   ```

2. In `$HOME/df-labs/env`, create a `Dockerfile` from `alpine:3.18.5` setting `ENV APP_MODE=production` and `ENV APP_PORT=9090`.
3. Build the image as `df-env:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Expose container ports (`dkr-expose-container-ports`)

1. Start the lab:

   ```bash
   tld start dkr-expose-container-ports
   ```

2. In `$HOME/df-labs/expose`, create a `Dockerfile` from `alpine:3.18.5` that exposes `8080/tcp` and `8443/tcp`.
3. Build the image as `df-expose:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Add image metadata with labels (`dkr-add-image-metadata-with-labels`)

1. Start the lab:

   ```bash
   tld start dkr-add-image-metadata-with-labels
   ```

2. In `$HOME/df-labs/labels`, create a `Dockerfile` from `alpine:3.18.5` with `LABEL maintainer="platform-team"` and `LABEL version="1.0"`.
3. Build the image as `df-labels:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

