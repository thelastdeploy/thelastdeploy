# Stage Definition and Artifact Transfer

Every `FROM` instruction starts a new stage. While you can reference earlier stages by zero-based index (`COPY --from=0 ...`), **named stages** make Dockerfiles self-documenting and resilient to reordering.

---

## Naming Stages with `AS`

Append `AS <stage-name>` to any `FROM` instruction:

```dockerfile
FROM alpine:3.18.5 AS generator
RUN echo "artifact-data" > /tmp/output.txt

FROM alpine:3.18.5 AS runtime
COPY --from=generator /tmp/output.txt /etc/output.txt
```

- Stage names are case-insensitive in `Dockerfile` references, though lowercase names like `builder`, `assets`, and `runtime` are standard convention.
- If you add or reorder stages later, `COPY --from=generator` continues to work, whereas `COPY --from=0` would break silently.

---

## Copying Artifacts Across Multiple Stages

A stage can copy artifacts from **any** earlier stage—or even from an external image:

```dockerfile
# Copy from an earlier named stage
COPY --from=builder /out/server /usr/local/bin/server

# Copy from an external official image without building it
COPY --from=busybox:1.36 /bin/busybox /bin/busybox
```

You can also chain three or more stages (for example, `deps` -> `builder` -> `runtime`), where `runtime` pulls compiled binaries from `builder` and static assets from `assets`.

---

## Selecting a Build Stage with `--target`

By default, `docker build` builds up to the **last** stage in the `Dockerfile`. Pass `--target <stage-name>` to stop at a specific stage:

```bash
docker build --target builder -t myapp:builder .
```

This is useful for inspecting intermediate build outputs, running tests in a `test` stage, or building a `dev` image.

---

## Lab Tasks

### Task 1: Create Basic Multi-Stage Dockerfile (`dkr-create-basic-multi-stage-dockerfile`)

1. Start the lab:
   ```bash
   tld start dkr-create-basic-multi-stage-dockerfile
   ```
2. Update `$HOME/msb-labs/basic/Dockerfile` to add a second stage that copies `/build/release.txt` from the first stage into `/app/release.txt` without copying `/build/build-only.tmp`, and build `msb-basic:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Name and Reference Build Stages (`dkr-name-and-reference-build-stages`)

1. Start the lab:
   ```bash
   tld start dkr-name-and-reference-build-stages
   ```
2. Update `$HOME/msb-labs/named/Dockerfile` to name the first stage `compiler` and the final stage `runner`, copy `/out/artifact.txt` using `--from=compiler`, and build `msb-named:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Copy Artifacts Between Build Stages (`dkr-copy-artifacts-between-build-stages`)

1. Start the lab:
   ```bash
   tld start dkr-copy-artifacts-between-build-stages
   ```
2. Update `$HOME/msb-labs/transfer/Dockerfile` so the final stage copies `/out/api.bin` from `backend` and `/dist/index.html` from `frontend`, then build `msb-transfer:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Select Build Stage Target (`dkr-select-build-stage-target`)

1. Start the lab:
   ```bash
   tld start dkr-select-build-stage-target
   ```
2. Build only the `tester` stage of `$HOME/msb-labs/target-stage/Dockerfile` using `--target tester` tagged as `msb-tester:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

