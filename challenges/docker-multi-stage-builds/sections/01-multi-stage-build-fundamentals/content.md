# Multi-Stage Build Fundamentals

In a traditional single-stage `Dockerfile`, every tool you install to compile, bundle, or test an application—compilers, SDKs, package managers, header files, and build caches—ends up inside the final container image. Even if you delete temporary files in a later `RUN` instruction, earlier layers still retain them.

**Multi-stage builds** solve this cleanly inside a single `Dockerfile`.

---

## How Multi-Stage Builds Work

Each `FROM` instruction in a `Dockerfile` begins a **new build stage** with its own base image and filesystem:

```dockerfile
# Stage 1: Build stage
FROM alpine:3.18.5 AS builder
WORKDIR /build
RUN echo "compiled-binary-v1" > /build/app.bin

# Stage 2: Final runtime stage
FROM alpine:3.18.5
WORKDIR /app
COPY --from=builder /build/app.bin /app/app.bin
CMD ["cat", "/app/app.bin"]
```

When Docker builds this `Dockerfile`:

1. Stage 1 (`builder`) compiles or prepares `/build/app.bin`.
2. Stage 2 starts fresh from a clean base image and copies **only** `/build/app.bin` from `builder` using `COPY --from=builder`.
3. Only the final stage becomes the output image—all compilers, source code, and intermediate artifacts from `builder` are discarded.

---

## Why Multi-Stage Builds Matter

| Benefit | Explanation |
| :--- | :--- |
| **Dramatically smaller images** | Final images contain only the runtime binary/assets, not gigabytes of compilers or `node_modules` dev tools. |
| **Reduced attack surface** | Removing `gcc`, `git`, `curl`, `npm`, or shells from runtime images limits what an attacker can use if a container is compromised. |
| **Single maintainable `Dockerfile`** | Replaces fragile "builder pattern" shell scripts that coordinated two separate Dockerfiles and `docker cp`. |
| **Targetable workflows** | One `Dockerfile` can define `dev`, `test`, and `prod` stages selectable via `--target`. |

> [!NOTE]
> With BuildKit enabled, independent stages that do not depend on each other can execute in parallel, and unreachable stages are skipped automatically when `--target` is specified.

