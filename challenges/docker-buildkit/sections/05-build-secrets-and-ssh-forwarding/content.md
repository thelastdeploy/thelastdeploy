# Build Secrets and SSH Forwarding

Passing API tokens, private package registry credentials, or SSH keys via `ARG`, `ENV`, or `COPY` is unsafe: even if you delete a file in a later `RUN` instruction, it remains permanently inside earlier image layers and `docker history`.

BuildKit solves this with **ephemeral build-time mounts** that never persist into any image layer.

---

## Passing Build Secrets (`--secret` + `--mount=type=secret`)

1. **In the `Dockerfile`**, mount the secret only for the single `RUN` instruction that needs it:
   ```dockerfile
   # syntax=docker/dockerfile:1
   FROM alpine:3.18.5
   RUN --mount=type=secret,id=api_token \
       TOKEN=$(cat /run/secrets/api_token) && \
       echo "authenticated-with-length-${#TOKEN}" > /etc/auth-check
   ```
   By default, a secret with `id=api_token` is mounted read-only at `/run/secrets/api_token`. You can override the path with `target=/custom/path`.

2. **On the CLI**, pass the secret from a file or environment variable:
   ```bash
   # From a file
   docker build --secret id=api_token,src=./dummy-token.txt -t myapp:1.0 .

   # From an environment variable
   API_TOKEN="dummy-val" docker build --secret id=api_token,env=API_TOKEN -t myapp:1.0 .
   ```

Once that `RUN` instruction finishes, `/run/secrets/api_token` is unmounted and **never** written to the image layer or build cache.

---

## Forwarding SSH Agent Sockets (`--ssh` + `--mount=type=ssh`)

When a build needs to clone private repositories without copying private SSH keys into the image:

1. Ensure `ssh-agent` is running on the host (`eval "$(ssh-agent -s)" && ssh-add ~/.ssh/id_ed25519`).
2. In the `Dockerfile`, mount the forwarded agent socket:
   ```dockerfile
   # syntax=docker/dockerfile:1
   FROM alpine:3.18.5
   RUN --mount=type=ssh test -S "$SSH_AUTH_SOCK" && echo "ssh-agent-forwarded" > /etc/ssh-ok
   ```
3. Pass `--ssh default` to `docker build`:
   ```bash
   docker build --ssh default -t myapp:1.0 .
   ```

---

## Lab Tasks

### Task 1: Pass Build Secret to BuildKit (`dkr-pass-build-secret-to-buildkit`)

1. Start the lab:
   ```bash
   tld start dkr-pass-build-secret-to-buildkit
   ```
2. Build `$HOME/bk-labs/pass-secret` as `bk-secret-pass:1.0` passing the disposable secret file `dummy_token.txt` as `id=repo_token` so `/etc/token-status` records `token-present` without storing the secret itself in the image.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Mount Build Secret in Dockerfile (`dkr-mount-build-secret-in-dockerfile`)

1. Start the lab:
   ```bash
   tld start dkr-mount-build-secret-in-dockerfile
   ```
2. Update `$HOME/bk-labs/mount-secret/Dockerfile` to mount secret `id=npm_auth` at custom target `/tmp/npm_auth` using `RUN --mount=type=secret`, extract its length into `/etc/secret-len`, and build `bk-secret-mount:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Forward SSH Agent to BuildKit (`dkr-forward-ssh-agent-to-buildkit`)

1. Start the lab:
   ```bash
   tld start dkr-forward-ssh-agent-to-buildkit
   ```
2. Update `$HOME/bk-labs/ssh-forward/Dockerfile` to use `RUN --mount=type=ssh`, ensure an SSH agent socket is active, and build `bk-ssh:1.0` using `--ssh default`.
3. Validate your solution:
   ```bash
   tld check
   ```

