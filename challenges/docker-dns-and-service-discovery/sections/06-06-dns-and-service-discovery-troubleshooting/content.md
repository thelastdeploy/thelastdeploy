## DNS and Service Discovery Troubleshooting

When container-to-container DNS fails, the cause is almost always one of three issues: containers running on the default `bridge` network, a missing or misspelled `--network-alias`, or a stale container left running with the same alias.

---

## 1. Diagnostic Checklist

1. **Check `/etc/resolv.conf` inside the client container**:
   If it does not list `127.0.0.11`, the container is only on the default `bridge` network.
2. **Inspect the shared network (`docker network inspect <net>`)**:
   Confirm both the client and target container are attached to the same user-defined network.
3. **Check `Aliases` on the target container**:
   Ensure the expected service alias is configured on that network, and no legacy/stale container is still holding the same alias.

---

## Lab Tasks

### Task 1: Diagnose container name resolution failure (`dkr-diagnose-container-name-resolution-failure`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-container-name-resolution-failure
   ```

2. `dns-broken-1` (`nginx:alpine`) and `dns-broken-2` (`alpine:3.18.5`) are both running on the **default `bridge`** network, so `dns-broken-2` cannot resolve `http://dns-broken-1`.
3. Create a user-defined bridge network `dns-fixed-net`, connect both `dns-broken-1` and `dns-broken-2` to `dns-fixed-net`, and verify that `dns-broken-2` can reach `http://dns-broken-1` over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate DNS failures between containers (`dkr-investigate-dns-failures-between-containers`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-dns-failures-between-containers
   ```

2. `dns-api-caller` and `dns-auth-svc` (`nginx:alpine`) are on `dns-mismatch-net`, but `dns-api-caller` tries to reach `http://auth-service` while `dns-auth-svc` only has alias `auth-v1`.
3. Update `dns-auth-svc`'s attachment on `dns-mismatch-net` to add the alias `auth-service` so that `auth-service` resolves to `dns-auth-svc` and `dns-api-caller` can reach `http://auth-service` over HTTP.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Debug stale service discovery records (`dkr-debug-stale-service-discovery-records`)

1. Start the lab:

   ```bash
   tld start dkr-debug-stale-service-discovery-records
   ```

2. On `dns-stale-net`, a legacy container `dns-v1` (not running Nginx) is still running with `--network-alias app-backend`, causing `http://app-backend` from `dns-probe-client` to intermittently hit the wrong container instead of `dns-v2` (`nginx:alpine`).
3. Inspect `dns-stale-net`, identify and remove the stale `dns-v1` container, and verify `http://app-backend` resolves exclusively to `dns-v2`.
4. Validate your solution:

   ```bash
   tld check
   ```

