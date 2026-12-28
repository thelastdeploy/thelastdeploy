## Bridge Network Addressing and Troubleshooting

By default, Docker's IPAM driver picks an available subnet (like `172.18.0.0/16`) automatically. When you need predictable addressing—to avoid corporate VPN IP overlaps or assign static container IPs—configure explicit `--subnet` and `--gateway` ranges.

---

## 1. Custom Subnets and Gateways

```bash
docker network create \
  --driver bridge \
  --subnet 172.28.0.0/24 \
  --gateway 172.28.0.1 \
  br-custom-cidr
```

---

## 2. Assigning a Static Container IP (`--ip`)

Docker only allows `--ip` on networks created with a user-defined `--subnet`:

```bash
docker run -d --name static-box --network br-static-net --ip 172.29.0.50 alpine:3.18.5 sleep 1000
```

---

## 3. Troubleshooting Bridge Connectivity

When two containers cannot communicate by name:
1. Inspect both containers' `.NetworkSettings.Networks` to confirm they share the **same** user-defined bridge.
2. Verify the target process is actually listening on the expected port inside its container.

---

## Lab Tasks

### Task 1: Configure bridge network subnet (`dkr-configure-bridge-network-subnet`)

1. Start the lab:

   ```bash
   tld start dkr-configure-bridge-network-subnet
   ```

2. Create a bridge network named `br-custom-cidr` with `--subnet 172.28.0.0/24` and `--gateway 172.28.0.1`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Configure container static IP on bridge (`dkr-configure-container-static-ip-on-bridge`)

1. Start the lab:

   ```bash
   tld start dkr-configure-container-static-ip-on-bridge
   ```

2. Bridge network `br-static-net` (`172.29.0.0/24`) already exists.
3. Run a detached `alpine:3.18.5` container named `br-static-box` (`sleep 1000`) on `br-static-net` with static IP `172.29.0.50`.
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Inspect bridge network gateway (`dkr-inspect-bridge-network-gateway`)

1. Start the lab:

   ```bash
   tld start dkr-inspect-bridge-network-gateway
   ```

2. Inspect `br-gw-net` and check the routing table inside `br-gw-box` to identify the default gateway IP.
3. Write it to `$HOME/br-labs/gateway.txt`:
   ```text
   gateway=<gateway-ip>
   ```
4. Validate your solution:

   ```bash
   tld check
   ```

### Task 4: Diagnose bridge network connectivity (`dkr-diagnose-bridge-network-connectivity`)

1. Start the lab:

   ```bash
   tld start dkr-diagnose-bridge-network-connectivity
   ```

2. `br-db` is listening on port `5432` on `br-diag-net`, while `br-web` cannot reach `br-db:5432`.
3. Inspect `br-web`'s network attachment, connect `br-web` to `br-diag-net`, and verify that `br-web` can reach `br-db` on TCP port `5432`.
4. Validate your solution:

   ```bash
   tld check
   ```

