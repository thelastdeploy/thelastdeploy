## Introduction to Dockerfiles

A **Dockerfile** is a plain-text recipe that tells `docker build` how to assemble a Docker image step by step—from choosing a base image to copying application files and defining the startup command.

---

## 1. How `docker build` Works

When you run:

```bash
docker build -t my-app:1.0 .
```

1. **Build context**: The `.` at the end tells the Docker CLI to package the current directory (minus anything excluded by `.dockerignore`) and send it to `dockerd`.
2. **Layer-by-layer execution**: `dockerd` executes each instruction in the `Dockerfile` in order. Instructions that modify the filesystem (`FROM`, `RUN`, `COPY`, `ADD`) create a new read-only image layer.
3. **Tagging**: `-t my-app:1.0` assigns a repository name and tag to the resulting image.

---

## 2. Anatomy of a Minimal Dockerfile

```dockerfile
FROM alpine:3.18.5
RUN mkdir -p /app
COPY app.sh /app/app.sh
CMD ["/app/app.sh"]
```

- Every `Dockerfile` begins with `FROM` (except rare `ARG` declarations before `FROM`).
- Instructions are conventionally written in `UPPERCASE` to distinguish them from their arguments.

