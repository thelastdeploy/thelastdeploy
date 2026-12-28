## .dockerignore and Context Exclusion

The `.dockerignore` file sits at the root of the build context and uses `.gitignore`-style patterns to exclude files and directories **before** the CLI sends the context to `dockerd`.

---

## 1. Common `.dockerignore` Patterns

```text
# Ignore all log files anywhere in the context
**/*.log
*.log

# Ignore directories
tmp/
.git/
build-artifacts/

# Ignore secrets
.env
*.pem
.ssh/
```

You can also use `!` to re-include a specific file after a broad rule (for example, `*.md` followed by `!README.md`).

---

## 2. Why `.dockerignore` Matters for Security & Cache

- **Security**: Prevents `.env`, SSH keys, and `.git` history from being baked into image layers.
- **Speed**: Prevents `node_modules/`, `dist/`, or large artifacts from being tarred and sent to `dockerd`.
- **Cache stability**: Prevents log files or editor temp files from invalidating `COPY . .` build caches.

---

## Lab Tasks

### Task 1: Create .dockerignore rules (`dkr-create-dockerignore-rules`)

1. Start the lab:

   ```bash
   tld start dkr-create-dockerignore-rules
   ```

2. `$HOME/bc-labs/rules/` contains `app.py`, `debug.log`, `tmp/cache.dat`, and `Dockerfile`.
3. Create `$HOME/bc-labs/rules/.dockerignore` excluding `*.log` and `tmp/`, then build `bc-rules:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Exclude sensitive files from build context (`dkr-exclude-sensitive-files-from-build-context`)

1. Start the lab:

   ```bash
   tld start dkr-exclude-sensitive-files-from-build-context
   ```

2. `$HOME/bc-labs/secrets/` contains `server.txt`, `.env`, `creds.pem`, `.ssh/id_rsa`, and `Dockerfile`.
3. Create `$HOME/bc-labs/secrets/.dockerignore` to exclude `.env`, `*.pem`, and `.ssh/`, then build `bc-safe:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Debug unexpected build context files (`dkr-debug-unexpected-build-context-files`)

1. Start the lab:

   ```bash
   tld start dkr-debug-unexpected-build-context-files
   ```

2. `$HOME/bc-labs/debug/` has a broken `.dockerignore` that fails to exclude `notes.md` and `build-artifacts/out.bin`.
3. Fix `$HOME/bc-labs/debug/.dockerignore` so both `notes.md` and `build-artifacts/` are excluded while `app.conf` is kept, then build `bc-debug:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

