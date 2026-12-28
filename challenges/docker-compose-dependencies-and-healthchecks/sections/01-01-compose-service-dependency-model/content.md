## Compose Service Dependency Model

Multi-container applications rarely start in isolation: an API server may need a database, a migrator may need to finish before the API boots, and a worker may depend on a message broker.

---

## 1. Startup Order vs. Application Readiness

A critical distinction in Docker Compose:

- **Default `depends_on` (short syntax)** only guarantees **container start order** (`service_started`). As soon as the dependency container's PID 1 is launched, Compose starts the dependent container—even if the database inside is still initializing.
- **Health-conditioned `depends_on` (`service_healthy`)** waits until the dependency's `healthcheck` reports `healthy` before starting the dependent service.
- **Completion-conditioned `depends_on` (`service_completed_successfully`)** waits for a one-shot initialization or migration service to exit with code `0`.

---

## 2. Startup-Time Coordination Only

`depends_on` governs **startup** (and shutdown order). It does **not** automatically restart or stop a dependent service if its dependency crashes or becomes `unhealthy` later at runtime—applications must still handle transient connection retries themselves.

