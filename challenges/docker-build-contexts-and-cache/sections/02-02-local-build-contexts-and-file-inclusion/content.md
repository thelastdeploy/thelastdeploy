## Local Build Contexts and File Inclusion

When `COPY . .` runs in a Dockerfile, it copies **every** file that was included in the build context. Inspecting what ends up in the image—and scoping `COPY` and `-f` properly—keeps builds predictable.

---

## 1. Inspecting Context Inclusion

If a Dockerfile uses `COPY . .`, any file in the context directory (including the `Dockerfile` itself, `docs/`, or temporary files) is copied into the image unless excluded.

---

## 2. Scoping Contexts with `-f` and Selective `COPY`

When a project places Dockerfiles in a `docker/` subdirectory:

```text
project/
├── docker/
│   └── Dockerfile
├── src/
│   └── index.txt
└── extra/
    └── junk.txt
```

Run `docker build` from `project/` with `-f docker/Dockerfile`, and use selective `COPY src/ ./src/` in the Dockerfile so `extra/junk.txt` is never copied into the image.

---

## Lab Tasks

### Task 1: Inspect local build context (`dkr-inspect-local-build-context`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-local-build-context
   ```

2. `$HOME/bc-labs/inspect/` contains a `Dockerfile` (`WORKDIR /ctx`, `COPY . .`) alongside `src/app.txt` and `docs/readme.md`.
3. Build `bc-inspect:1.0` from `$HOME/bc-labs/inspect`, then list all files under `/ctx` inside a container from the built image (sorted) and save the output to `$HOME/bc-labs/context_files.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Control build context file inclusion (`dkr-control-build-context-file-inclusion`)

1. Start the lab:

   ```bash
   tld start dkr-control-build-context-file-inclusion
   ```

2. `$HOME/bc-labs/scope/` has `docker/Dockerfile`, `src/index.txt`, and `extra/junk.txt`.
3. Update `$HOME/bc-labs/scope/docker/Dockerfile` so it only copies `src/` into `/app/src/` (instead of `COPY . .`), then build `bc-scoped:1.0` from `$HOME/bc-labs/scope` using `-f docker/Dockerfile`.
4. Validate your solution:

   ```bash
   tld check
   ```

