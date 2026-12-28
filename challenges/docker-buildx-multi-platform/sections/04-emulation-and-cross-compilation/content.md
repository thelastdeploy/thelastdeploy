# Emulation and Cross-Compilation

When building a `linux/arm64` image on a `linux/amd64` machine, there are two fundamentally different execution strategies: **QEMU emulation** and **native cross-compilation**.

---

## QEMU User-Mode Emulation (`binfmt_misc`)

QEMU translates foreign CPU instructions (such as `aarch64` instructions on an `x86_64` CPU) transparently via the Linux kernel's `binfmt_misc` handler:

```bash
# Register QEMU emulators on a host with privileged access
docker run --privileged --rm tonistiigi/binfmt --install all
```

- **Pros:** Works with any language or `RUN apt-get` / `RUN apk add` step without changing your `Dockerfile`.
- **Cons:** Significantly slower (often 5x–15x slower) for CPU-intensive compilation.

---

## Native Cross-Compilation (`FROM --platform=$BUILDPLATFORM`)

Compilers such as Go, Rust, and TypeScript/Node bundlers can run **natively** on `BUILDPLATFORM` while emitting binaries or bundles for `TARGETPLATFORM`:

```dockerfile
FROM --platform=$BUILDPLATFORM golang:1.21-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY main.go .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -o /out/app main.go

FROM alpine:3.18.5
COPY --from=builder /out/app /usr/local/bin/app
ENTRYPOINT ["/usr/local/bin/app"]
```

- **Pros:** Native CPU speed—no QEMU instruction translation during compilation.
- **Cons:** Requires a compiler/toolchain that supports cross-targeting (`GOOS`/`GOARCH`).

---

## Lab Tasks

### Task 1: Configure QEMU Build Emulation (`dkr-configure-qemu-build-emulation`)

1. Start the lab:
   ```bash
   tld start dkr-configure-qemu-build-emulation
   ```
2. Verify QEMU / `binfmt_misc` platform registration and builder platform support, and record the `linux/arm64` capability check in `$HOME/bx-labs/qemu/qemu-status.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Cross-Compile Go for Multiple Platforms (`dkr-cross-compile-go-for-multiple-platforms`)

1. Start the lab:
   ```bash
   tld start dkr-cross-compile-go-for-multiple-platforms
   ```
2. Complete `$HOME/bx-labs/go-cross/Dockerfile` using `FROM --platform=$BUILDPLATFORM golang:1.21-alpine` with `GOOS=$TARGETOS GOARCH=$TARGETARCH` and build `--platform linux/amd64,linux/arm64` to `$HOME/bx-labs/go-cross/go-multi.tar`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Compare Emulation and Cross-Compilation (`dkr-compare-emulation-and-cross-compilation`)

1. Start the lab:
   ```bash
   tld start dkr-compare-emulation-and-cross-compilation
   ```
2. Inspect `Dockerfile.emulated` vs `Dockerfile.cross` in `$HOME/bx-labs/compare-strategy`, build `cross.tar` with `Dockerfile.cross` for `linux/amd64,linux/arm64`, and document the key architectural difference in `comparison.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

