# Container Health and Readiness

A container can show `Up` in `docker ps` while the application inside is deadlocked or returning HTTP 500 errors. Docker's `HEALTHCHECK` runs a periodic probe inside the container to track application health (`starting`, `healthy`, or `unhealthy`).

---

## Important Limitations of Docker `HEALTHCHECK`

1. **No automatic restart:** When a container transitions to `unhealthy`, Docker Engine does **not** restart or stop it automatically (unlike Swarm or Kubernetes liveness probes). External monitors or auto-heal tools must act on the `unhealthy` event.
2. **Not full orchestration readiness:** While Compose supports `depends_on: { condition: service_healthy }` at startup, standalone Docker has no built-in load-balancer traffic gating when an already-running container becomes `unhealthy`.

---

## Healthcheck Timing Options

```bash
docker run -d --name web \
  --health-cmd="wget -qO- http://localhost:80/ || exit 1" \
  --health-interval=5s \
  --health-timeout=2s \
  --health-retries=3 \
  --health-start-period=10s \
  nginx:alpine
```

Inspect the last 5 probe results (including exit code and output) with:

```bash
docker inspect --format '{{json .State.Health.Log}}' web
```

---

## Lab Tasks

### Task 1: Define Container Healthcheck (`dkr-define-container-healthcheck`)

1. Start the lab:
   ```bash
   tld start dkr-define-container-healthcheck
   ```
2. Run `obs-hc-web` (`nginx:alpine`) with a healthcheck probing `http://localhost:80/` and wait until `State.Health.Status` is `healthy`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Configure Healthcheck Timing (`dkr-configure-healthcheck-timing`)

1. Start the lab:
   ```bash
   tld start dkr-configure-healthcheck-timing
   ```
2. Start `obs-hc-timed` (`alpine:3.18.5`) with `--health-interval=5s`, `--health-timeout=2s`, `--health-retries=3`, and `--health-start-period=10s`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Unhealthy Container State (`dkr-investigate-unhealthy-container-state`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-unhealthy-container-state
   ```
2. Inspect `obs-hc-unhealthy` to see why its healthcheck is failing (`State.Health.Log`), fix the missing `/tmp/ready` marker inside it (or observe its transition to `healthy`), and record the failing probe output in `$HOME/obs-labs/hc-unhealthy/failing-output.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Monitor Healthcheck History (`dkr-monitor-healthcheck-history`)

1. Start the lab:
   ```bash
   tld start dkr-monitor-healthcheck-history
   ```
2. Export `State.Health.Log` from `obs-hc-hist` using `docker inspect` to `$HOME/obs-labs/hc-hist/history.json`.
3. Validate your solution:
   ```bash
   tld check
   ```

