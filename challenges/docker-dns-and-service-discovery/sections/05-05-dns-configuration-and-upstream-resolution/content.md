## DNS Configuration and Upstream Resolution

When a container looks up an external hostname (not another container on its network), Docker forwards the query to upstream DNS resolvers. You can customize both the upstream DNS servers (`--dns`) and search domains (`--dns-search`) per container.

---

## 1. Custom DNS Servers (`--dns`)

```bash
docker run -d --name dns-custom-resolver \
  --dns 1.1.1.1 --dns 8.8.8.8 \
  alpine:3.18.5 sleep 1000
```

- On the **default `bridge`**, `--dns` writes `1.1.1.1` and `8.8.8.8` directly into `/etc/resolv.conf`.
- On a **user-defined bridge**, `/etc/resolv.conf` still points to `127.0.0.11`, and `dockerd` uses `1.1.1.1` / `8.8.8.8` as the upstream forwarders (visible in `HostConfig.Dns`).

---

## 2. DNS Search Domains (`--dns-search`)

```bash
docker run -d --name dns-search-box \
  --dns-search prod.internal --dns-search svc.local \
  alpine:3.18.5 sleep 1000
```

Search domains append suffixes automatically when resolving short hostnames.

---

## Lab Tasks

### Task 1: Configure container DNS server (`dkr-configure-container-dns-server`)

1. Start the lab:

   ```bash
   tld start dkr-configure-container-dns-server
   ```

2. Run a detached `alpine:3.18.5` container named `dns-custom-resolver` (`sleep 1000`) configured with `--dns 1.1.1.1 --dns 8.8.8.8`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure container DNS search domains (`dkr-configure-container-dns-search-domains`)

1. Start the lab:

   ```bash
   tld start dkr-configure-container-dns-search-domains
   ```

2. Run a detached `alpine:3.18.5` container named `dns-search-box` (`sleep 1000`) configured with `--dns-search prod.internal --dns-search svc.local`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare container and host DNS resolution (`dkr-compare-container-and-host-dns-resolution`)

1. Start the lab:

   ```bash
   tld start dkr-compare-container-and-host-dns-resolution
   ```

2. Container `dns-cmp-box` is running on user-defined network `dns-cmp-net` with `--dns 9.9.9.9`.
3. Inspect `/etc/resolv.conf` inside `dns-cmp-box` and `HostConfig.Dns` in its container configuration, then write both to `$HOME/dns-labs/dns_upstream.txt`:
   ```text
   resolv_nameserver=<nameserver-ip>
   configured_upstream=<upstream-dns-ip>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

