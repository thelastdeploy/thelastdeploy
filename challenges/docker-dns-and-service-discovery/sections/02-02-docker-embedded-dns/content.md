## Docker Embedded DNS

Docker's embedded DNS server listens on **`127.0.0.11`** inside the container's network namespace—**only** when the container is attached to a **user-defined** network.

---

## 1. Inspecting `/etc/resolv.conf` Inside a Container

On a user-defined bridge:

```bash
docker exec my-usr-box cat /etc/resolv.conf
# nameserver 127.0.0.11
```

On the default `bridge` network (`docker0`), Docker copies the host's `/etc/resolv.conf` resolvers instead and does **not** configure `127.0.0.11`.

---

## 2. Testing Name Resolution

Inside Alpine containers, `getent hosts <name>` or `nslookup <name>` tests DNS resolution directly:

```bash
docker exec dns-client getent hosts dns-target
```

---

## Lab Tasks

### Task 1: Investigate Docker embedded DNS (`dkr-investigate-docker-embedded-dns`)

1. Start the lab:

   ```bash
   tld start dkr-investigate-docker-embedded-dns
   ```

2. Container `dns-probe` is running on user-defined network `dns-embedded-net`.
3. Inspect `/etc/resolv.conf` inside `dns-probe` and write the `nameserver` IP to `$HOME/dns-labs/embedded_dns.txt`:
   ```text
   nameserver=<nameserver-ip>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Inspect container resolver configuration (`dkr-inspect-container-resolver-configuration`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-container-resolver-configuration
   ```

2. `dns-def-box` is on the default `bridge`, while `dns-usr-box` is on `dns-check-net`.
3. Compare `/etc/resolv.conf` in both containers and record whether each uses `127.0.0.11` in `$HOME/dns-labs/resolver_compare.txt`:
   ```text
   default_uses_embedded=<yes|no>
   user_uses_embedded=<yes|no>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Test container name resolution (`dkr-test-container-name-resolution`)

1. Start the lab:

   ```bash
   tld start dkr-test-container-name-resolution
   ```

2. `dns-target` and `dns-client` are running on `dns-test-net`.
3. Resolve `dns-target` from inside `dns-client` and save **only the resolved IP address** to `$HOME/dns-labs/resolved_ip.txt`.
4. Validate your solution:

   ```bash
   tld check
   ```

