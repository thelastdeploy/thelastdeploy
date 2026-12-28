# Multi-Stage Build Patterns

Multi-stage builds follow recurring patterns across different application stacks. Whether you are compiling a statically linked binary or bundling static web assets, the structure remains clean and predictable.

---

## Pattern 1: Compiled Backend Application (Go)

Go compiles into a single static binary when `CGO_ENABLED=0` is set, making it an ideal match for a `builder` + `scratch` (or `alpine`) multi-stage build:

```dockerfile
FROM golang:1.21-alpine AS builder
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 go build -o /out/server main.go

FROM alpine:3.18.5
COPY --from=builder /out/server /usr/local/bin/server
ENTRYPOINT ["/usr/local/bin/server"]
```

The `golang:1.21-alpine` SDK (~250 MB+) stays in the `builder` stage, while the final image contains only `alpine` + the compiled binary.

---

## Pattern 2: Static Frontend Bundle + Web Server

Frontend builds require Node/npm or asset processors during build time, but at runtime only need a lightweight HTTP server (`nginx:alpine`) serving the compiled `dist/` directory:

```dockerfile
FROM alpine:3.18.5 AS assets
WORKDIR /src
COPY index.html .
RUN mkdir -p /dist && sed 's/__VERSION__/1.0.0/g' index.html > /dist/index.html

FROM nginx:alpine
COPY --from=assets /dist /usr/share/nginx/html
```

---

## Pattern 3: Reusable Base Stage

When multiple stages share common dependencies, OS packages, or environment settings, define a `base` stage and inherit from it with `FROM base AS ...`:

```dockerfile
FROM alpine:3.18.5 AS base
RUN mkdir -p /app && echo "shared-config=true" > /app/shared.conf

FROM base AS builder
RUN echo "compiled" > /app/build.out

FROM base AS runtime
COPY --from=builder /app/build.out /app/build.out
```

---

## Lab Tasks

### Task 1: Build Go Application with Multiple Stages (`dkr-build-go-application-with-multiple-stages`)

1. Start the lab:
   ```bash
   tld start dkr-build-go-application-with-multiple-stages
   ```
2. Complete `$HOME/msb-labs/go-app/Dockerfile` to compile `main.go` with `CGO_ENABLED=0 go build` in the `golang:1.21-alpine` builder stage, copy the binary to a minimal `alpine:3.18.5` final stage, and build `msb-go:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Build Static Frontend with Multi-Stage Dockerfile (`dkr-build-static-frontend-with-multi-stage-dockerfile`)

1. Start the lab:
   ```bash
   tld start dkr-build-static-frontend-with-multi-stage-dockerfile
   ```
2. Complete `$HOME/msb-labs/frontend-app/Dockerfile` so the `builder` stage renders `index.html.tmpl` into `/dist/index.html` and the `nginx:alpine` final stage serves it on port 80 as `msb-frontend:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Create Reusable Base Build Stage (`dkr-create-reusable-base-build-stage`)

1. Start the lab:
   ```bash
   tld start dkr-create-reusable-base-build-stage
   ```
2. Update `$HOME/msb-labs/reusable-base/Dockerfile` so both `builder` and `final` inherit from `base`, keeping `/etc/shared-env` from `base` and copying `/out/app.txt` from `builder` into `msb-reusable:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

