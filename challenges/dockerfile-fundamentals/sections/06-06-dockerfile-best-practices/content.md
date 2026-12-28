## Dockerfile Best Practices

Writing a Dockerfile that merely works is easy; writing one that builds fast, stays small, and avoids leaking sensitive files takes three key habits.

---

## 1. Exclude Sensitive and Unused Files with `.dockerignore`

Without a `.dockerignore` file, `COPY . .` sends **everything** in the build context—including `.git/`, local `.env` files, private keys, and build artifacts—into the image.

Create a `.dockerignore` in the build context root:

```text
.git
*.key
*.log
```

This keeps secrets out of image layers and speeds up `docker build` by shrinking the build context.

---

## 2. Order Instructions for Build Cache Efficiency

Docker caches each layer and invalidates the cache for an instruction—and **every instruction after it**—as soon as its inputs change.

Place **stable, slow-changing steps** (installing dependencies, creating system directories) **before** frequently changing `COPY` steps (application source code):

```dockerfile
FROM alpine:3.18.5
# Stable dependency/setup layer first
RUN echo "deps-installed" > /deps.txt
# Frequently changing app files last
COPY app.txt /app/app.txt
```

---

## 3. Combine Related `RUN` Steps

Every `RUN` instruction creates a new filesystem layer. Consolidate related build commands with `&&` into a single `RUN` instruction to minimize layer count and image size.

---

## Lab Tasks

### Task 1: Reduce unnecessary image content (`dkr-reduce-unnecessary-image-content`)

1. Start the lab:

   ```bash
   tld start dkr-reduce-unnecessary-image-content
   ```

2. `$HOME/df-labs/ignore/` contains `app.txt`, `secret.key`, and `.git/config`.
3. Create `$HOME/df-labs/ignore/.dockerignore` to exclude `*.key` and `.git`.
4. Write a `Dockerfile` in `$HOME/df-labs/ignore` (`FROM alpine:3.18.5`, `WORKDIR /app`, `COPY . .`) and build `df-clean:1.0`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Improve Dockerfile instruction order (`dkr-improve-dockerfile-instruction-order`)

1. Start the lab:

   ```bash
   tld start dkr-improve-dockerfile-instruction-order
   ```

2. `$HOME/df-labs/order/Dockerfile` currently places `COPY app.txt /app/app.txt` **before** `RUN echo "deps-installed" > /deps.txt`, causing the `RUN` cache to invalidate whenever `app.txt` changes.
3. Reorder `$HOME/df-labs/order/Dockerfile` so the `RUN` instruction comes **before** `COPY app.txt /app/app.txt`, and build `df-ordered:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Fix inefficient Dockerfile (`dkr-fix-inefficient-dockerfile`)

1. Start the lab:

   ```bash
   tld start dkr-fix-inefficient-dockerfile
   ```

2. `$HOME/df-labs/fix/Dockerfile` currently runs four separate `RUN` instructions to create `/opt/build/a`, `/opt/build/b`, `/opt/build/c`, and `/opt/build/d`.
3. Consolidate them into a **single** `RUN` instruction (using `&&`) and build `df-optimized:1.0`.
4. Validate your solution:

   ```bash
   tld check
   ```

