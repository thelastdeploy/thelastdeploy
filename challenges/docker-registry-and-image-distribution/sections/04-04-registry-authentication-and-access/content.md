## Registry Authentication and Access

Private container registries require authentication before allowing `docker pull` or `docker push`. The Docker CLI manages registry credentials with `docker login` and `docker logout`.

---

## 1. Logging In and Out (`docker login` / `docker logout`)

```bash
# Interactive or password-stdin login (preferred over -p in shell history)
echo "tldpass123" | docker login localhost:5001 -u tlduser --password-stdin

# Remove stored credentials when finished
docker logout localhost:5001
```

---

## 2. Where Docker Stores Registry Credentials

When you run `docker login`, the CLI records the registry entry in `$HOME/.docker/config.json` under the `auths` key:

```bash
jq '.auths | keys' "$HOME/.docker/config.json"
```

When you run `docker logout <registry>`, that registry entry is removed from `$HOME/.docker/config.json`.

---

## Lab Tasks

### Task 1: Authenticate with container registry (`dkr-authenticate-with-container-registry`)

1. Start the lab:

   ```bash
   tld start dkr-authenticate-with-container-registry
   ```

2. An authenticated private registry is running on `localhost:5001` with username `tlduser` and password `tldpass123`.
3. Log in to `localhost:5001` with `docker login`.
4. Tag `alpine:3.18.5` as `localhost:5001/secure/alpine:1.0` and push it to `localhost:5001`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Inspect registry authentication (`dkr-inspect-registry-authentication`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-registry-authentication
   ```

2. You are already logged into a private registry. Inspect `$HOME/.docker/config.json` with `jq` to find the authenticated registry host under `.auths`.
3. Save that registry host to `$HOME/reg-labs/auth_registry.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Configure private registry access (`dkr-configure-private-registry-access`)

1. Start the lab:

   ```bash
   tld start dkr-configure-private-registry-access
   ```

2. An authenticated registry at `localhost:5001` (user `tlduser`, password `tldpass123`) hosts `localhost:5001/private/tool:1.0`.
3. Log in to `localhost:5001`, pull `localhost:5001/private/tool:1.0`, and then log out of `localhost:5001` so credentials are not left stored on disk.
4. Validate your solution:

   ```bash
   tld check
   ```

