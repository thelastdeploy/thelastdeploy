## `depends_on` and Startup Order

The `depends_on` attribute builds a directed acyclic graph (DAG) so Compose starts dependencies before their dependents and stops them in reverse order.

---

## 1. Short-Syntax `depends_on`

```yaml
services:
  db:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
  api:
    image: alpine:3.18.5
    command: ["sleep", "1000"]
    depends_on:
      - db
```

With short syntax, Compose waits only for `db`'s container to be created and started (`service_started`), **not** for any process inside `db` to finish initializing.

---

## Lab Tasks

### Task 1: Define Compose service dependency (`dkr-define-compose-service-dependency`)

1. Start the lab:

   ```bash
   tld start dkr-define-compose-service-dependency
   ```

2. In `$HOME/cdh-labs/dep/compose.yaml`, set `name: cdh-dep`, define `db` (`alpine:3.18.5`, `command: ["sleep", "1000"]`), and define `api` (`alpine:3.18.5`, `command: ["sleep", "1000"]`) with `depends_on: [db]`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure multiple service dependencies (`dkr-configure-multiple-service-dependencies`)

1. Start the lab:

   ```bash
   tld start dkr-configure-multiple-service-dependencies
   ```

2. In `$HOME/cdh-labs/multi-dep/compose.yaml`, set `name: cdh-multi`, define `db`, `cache` (both `alpine:3.18.5`, `command: ["sleep", "1000"]`), and `web` (`nginx:alpine`) depending on both `db` and `cache`.
3. Start the project in detached mode.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Investigate Compose startup order (`dkr-investigate-compose-startup-order`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-compose-startup-order
   ```

2. `$HOME/cdh-labs/order/compose.yaml` defines `db` (which sleeps 4s before creating `/shared/ready`) and `app` (which uses short-syntax `depends_on: [db]` and immediately checks `/shared/ready`).
3. Start the project in detached mode from `$HOME/cdh-labs/order` and inspect the logs of `app`.
4. Record whether short-syntax `depends_on` waited for `db` to be ready in `$HOME/cdh-labs/startup_order.txt`:
   ```text
   short_depends_on_waits_for_ready=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

