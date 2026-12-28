# Targeted and Conditional Builds

Instead of maintaining separate `Dockerfile.dev` and `Dockerfile.prod` files that drift out of sync, you can define multiple **target stages** inside a single `Dockerfile`.

---

## Development, Testing, and Production Targets

```dockerfile
FROM alpine:3.18.5 AS base
WORKDIR /app
COPY app.sh /app/app.sh

FROM base AS dev
ENV APP_MODE=development
RUN echo "dev-tools-installed" > /etc/dev-tools
CMD ["sh", "/app/app.sh"]

FROM base AS prod
ENV APP_MODE=production
CMD ["sh", "/app/app.sh"]
```

You can then build whichever target the workflow needs:

```bash
# Build local development image (includes dev tools)
docker build --target dev -t myapp:dev .

# Build lean production image (skips dev stage completely)
docker build --target prod -t myapp:prod .
```

---

## Conditional Stage Selection with `ARG`

You can also parameterize `FROM` using a global `ARG` declared before the first `FROM`:

```dockerfile
ARG ENV_TARGET=prod

FROM alpine:3.18.5 AS base
RUN echo "common" > /etc/common

FROM base AS dev
RUN echo "dev" > /etc/mode

FROM base AS prod
RUN echo "prod" > /etc/mode

FROM ${ENV_TARGET} AS final
```

Passing `--build-arg ENV_TARGET=dev` selects the `dev` stage as the parent of `final`, while omitting it defaults to `prod`.

---

## Lab Tasks

### Task 1: Build Specific Target Stage (`dkr-build-specific-target-stage`)

1. Start the lab:
   ```bash
   tld start dkr-build-specific-target-stage
   ```
2. Build only the `lint` stage from `$HOME/msb-labs/specific-target/Dockerfile` as `msb-lint:1.0` using `--target lint`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Create Development and Production Build Targets (`dkr-create-development-and-production-build-targets`)

1. Start the lab:
   ```bash
   tld start dkr-create-development-and-production-build-targets
   ```
2. Add `dev` and `prod` target stages to `$HOME/msb-labs/dev-prod/Dockerfile` and build both `msb-app:dev` (`--target dev`) and `msb-app:prod` (`--target prod`).
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Reuse Common Stages Across Build Targets (`dkr-reuse-common-stages-across-build-targets`)

1. Start the lab:
   ```bash
   tld start dkr-reuse-common-stages-across-build-targets
   ```
2. Configure `$HOME/msb-labs/common-reuse/Dockerfile` so both `worker` and `api` targets inherit from a common `deps` stage and copy compiled output from `builder`, then build `msb-api:1.0` and `msb-worker:1.0`.
3. Validate your solution:
   ```bash
   tld check
   ```

