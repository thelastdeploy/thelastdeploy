## Understanding Docker Build Contexts

Every `docker build` command takes a **build context**—usually the trailing `.` in `docker build -t my-app:1.0 .`. Understanding what the build context is explains why builds sometimes run slowly, why `COPY ../file` fails, and how `.dockerignore` works.

---

## 1. What Happens Before Instruction 1 Runs

Because Docker uses a client-server architecture:

1. The `docker` CLI reads the directory you specify as the build context (for example, `.`).
2. It filters out any paths matched by `.dockerignore`.
3. It streams the remaining files to `dockerd` (the daemon).
4. Only then does `dockerd` execute `FROM`, `COPY`, `RUN`, and the rest of your `Dockerfile`.

---

## 2. The Context Boundary Rule

`COPY` and `ADD` can **only** access files inside the build context. Attempting `COPY ../secret.txt /app/` fails because `../secret.txt` is outside the context sent to `dockerd`.

At the same time, you do **not** have to keep your `Dockerfile` at the root of the context—you can pass `-f docker/Dockerfile` while still using `.` as the build context:

```bash
docker build -f docker/Dockerfile -t my-app:1.0 .
```

