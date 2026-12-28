# Remote Logging Drivers

Centralizing logs off the host prevents log loss when containers or hosts are replaced. Docker supports forwarding directly from `dockerd` to remote collectors using drivers such as `syslog`, `fluentd`, and `gelf` (as well as cloud-managed drivers like `awslogs`, `gcplogs`, and `splunk`, which ship logs to cloud APIs using host/IAM credentials).

---

## Remote Driver Protocols

| Driver | Transport / Format | Typical Endpoint | Notes |
| :--- | :--- | :--- | :--- |
| `syslog` | RFC 3164/5424 over UDP/TCP/Unix | `udp://127.0.0.1:5514` | Widely supported; UDP is connectionless |
| `fluentd` | MessagePack over TCP | `127.0.0.1:24224` | Supports `fluentd-async=true` to avoid startup blocks |
| `gelf` | Graylog Extended Log Format (UDP/TCP) | `udp://127.0.0.1:12201` | Structured JSON payloads with container metadata |

---

## Dual-Logging Cache Behavior

In Docker Engine, **dual logging** caches logs locally (using the `local` ring-buffer format) even when a remote driver like `syslog` or `fluentd` is active—so `docker logs <container>` continues to work unless explicitly disabled (`--log-opt cache-disabled=true` or on drivers/versions without dual logging).

---

## Lab Tasks

### Task 1: Configure Syslog Logging Driver (`dkr-configure-syslog-logging-driver`)

1. Start the lab:
   ```bash
   tld start dkr-configure-syslog-logging-driver
   ```
2. Launch `log-syslog-app` with `--log-driver=syslog` and `--log-opt syslog-address=udp://127.0.0.1:5514` printing `syslog-test-msg` and verify the local UDP receiver captures it.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 2: Forward Container Logs to Fluentd (`dkr-forward-container-logs-to-fluentd`)

1. Start the lab:
   ```bash
   tld start dkr-forward-container-logs-to-fluentd
   ```
2. Launch `log-fluentd-app` with `--log-driver=fluentd`, `--log-opt fluentd-address=127.0.0.1:24224`, and `--log-opt fluentd-async=true` printing `fluentd-test-msg`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 3: Configure GELF Logging Driver (`dkr-configure-gelf-logging-driver`)

1. Start the lab:
   ```bash
   tld start dkr-configure-gelf-logging-driver
   ```
2. Launch `log-gelf-app` with `--log-driver=gelf` and `--log-opt gelf-address=udp://127.0.0.1:12201` printing `gelf-test-msg`.
3. Validate your solution:
   ```bash
   tld check
   ```

### Task 4: Compare Remote Logging Drivers (`dkr-compare-remote-logging-drivers`)

1. Start the lab:
   ```bash
   tld start dkr-compare-remote-logging-drivers
   ```
2. Inspect `log-rem-syslog`, `log-rem-fluentd`, and `log-rem-gelf` to record each container's `LogConfig.Type` and address option into `$HOME/log-labs/cmp-remote/remote-summary.txt`.
3. Validate your solution:
   ```bash
   tld check
   ```

