## Service Discovery Across Network Memberships

Docker's embedded DNS dynamically tracks network membership: containers see services on every user-defined network they belong to, and DNS records update automatically when containers are replaced.

---

## 1. Multi-Network Gateways

A container connected to both `dns-net-1` and `dns-net-2` can resolve services on **both** networks, while containers attached to only `dns-net-1` cannot resolve containers on `dns-net-2`.

---

## 2. Automatic DNS Updates on Recreation

When you remove and recreate a container with the same `--name` or `--network-alias` on a user-defined network, it receives a new IP address—and `127.0.0.11` immediately updates the DNS record so clients continue resolving the service name seamlessly.

---

## Lab Tasks

### Task 1: Discover services on shared network (`dkr-discover-services-on-shared-network`)

1. Start the lab:

   ```bash
   tld start dkr-discover-services-on-shared-network
   ```

2. `dns-db` (`5432`) and `dns-app` are running on `dns-shared-net`.
3. Start a detached `alpine:3.18.5` container named `dns-cache` (`nc -lk -p 11211`) on `dns-shared-net` with `--network-alias cache`.
4. Verify `dns-app` can connect to both `dns-db:5432` and `cache:11211`.
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Investigate service discovery with multiple networks (`dkr-investigate-service-discovery-with-multiple-networks`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-service-discovery-with-multiple-networks
   ```

2. `dns-gateway` is connected to both `dns-net-1` (where `dns-svc-1` runs) and `dns-net-2` (where `dns-svc-2` runs).
3. Test resolution from `dns-gateway` to both `dns-svc-1` and `dns-svc-2`, and from `dns-svc-1` to `dns-svc-2`.
4. Record your findings in `$HOME/dns-labs/multi_net.txt`:
   ```text
   gateway_sees_both=<yes|no>
   svc1_sees_svc2=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Observe service discovery after container recreation (`dkr-observe-service-discovery-after-container-recreation`)

1. Start the lab:

   ```bash
   tld start dkr-observe-service-discovery-after-container-recreation
   ```

2. `dns-ephemeral-svc` (alias `web-svc`) and `dns-consumer` are running on `dns-recreate-net`. Record `dns-ephemeral-svc`'s initial IP (`old_ip`).
3. Remove `dns-ephemeral-svc`, optionally start a temporary placeholder container (`dns-placeholder`, `alpine:3.18.5 sleep 1000` on `dns-recreate-net`), and recreate `dns-ephemeral-svc` (`nginx:alpine` on `dns-recreate-net` with alias `web-svc`) so it receives a new IP (`new_ip`).
4. Confirm that `dns-consumer` can reach `http://web-svc` over HTTP and write both IPs to `$HOME/dns-labs/recreate_ips.txt`:
   ```text
   old_ip=<initial-ip>
   new_ip=<current-ip>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

