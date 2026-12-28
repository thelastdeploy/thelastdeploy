# Logging Delivery and Backpressure

Docker supports two log delivery modes controlled by `--log-opt mode=...`:

| Mode | Behavior Under Slow/Blocked Driver | Trade-off |
| :--- | :--- | :--- |
| `blocking` (default) | Interrupts container `stdout`/`stderr` writes until driver catches up | Zero log loss, but can **freeze the application** |
| `non-blocking` | Writes into an in-memory ring buffer; drops oldest/new logs if full | Application **never stalls**, but logs may be dropped under sustained overload |

---

## Configuring Non-Blocking Delivery and Buffer Size

```bash
docker run -d --name fast-app \
  --log-driver=json-file \
  --log-opt mode=non-blocking \
  --log-opt max-buffer-size=4m \
  alpine:3.18.5 sleep infinity
```

- `mode=non-blocking` decouples application `write()` calls from disk or network I/O.
- `max-buffer-size` defaults to `1m` (1 MB per container); raising it (e.g., `4m`) absorbs short bursty spikes before dropping messages.

---

## Lab Tasks

### Task 1: Configure Non-Blocking Log Delivery (`dkr-configure-non-blocking-log-delivery`)

1. Start the lab:
   ```bash
   tld start dkr-configure-non-blocking-log-delivery
   ```
2. Start `log-nonblock-app` with `--log-opt mode=non-blocking` (`json-file`) and verify `HostConfig.LogConfig.Config.mode`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Test Logging Buffer Capacity (`dkr-test-logging-buffer-capacity`)

1. Start the lab:
   ```bash
   tld start dkr-test-logging-buffer-capacity
   ```
2. Start `log-buf-app` with `--log-opt mode=non-blocking` and `--log-opt max-buffer-size=4m` and verify both options in `LogConfig.Config`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Investigate Logging Delivery Failures (`dkr-investigate-logging-delivery-failures`)

1. Start the lab:
   ```bash
   tld start dkr-investigate-logging-delivery-failures
   ```
2. Inspect `log-fail-demo` (configured with `mode=blocking`) and remediate it by switching to `mode=non-blocking` with `max-buffer-size=2m`.
3. Validate your solution:
   ```bash
   tld check
   ```

