## Macvlan and IPvlan Drivers

Both `macvlan` and `ipvlan` attach containers directly to a host network interface (`parent=<iface>`) so containers appear on the underlying physical/L2 network without NAT or `docker-proxy`.

---

## 1. `macvlan`

`macvlan` assigns each container its own unique **MAC address** on the parent interface:

```bash
docker network create -d macvlan \
  --subnet 192.168.50.0/24 \
  --gateway 192.168.50.1 \
  -o parent=eth0 \
  drv-macvlan-net
```

Because each container has its own MAC, the parent NIC must support promiscuous mode, and switches with strict port-security MAC limits may block multiple MACs on one port.

---

## 2. `ipvlan`

`ipvlan` shares the **parent interface's MAC address** across all containers (supporting L2 mode or L3 routing mode), avoiding switch MAC-table limits:

```bash
docker network create -d ipvlan \
  --subnet 192.168.60.0/24 \
  -o parent=eth0 \
  -o ipvlan_mode=l2 \
  drv-ipvlan-net
```

> **Note:** The Linux kernel does not allow attaching both a `macvlan` network and an `ipvlan` network to the **same** parent interface at the same time.

---

## Lab Tasks

### Task 1: Create macvlan network (`dkr-create-macvlan-network`)

1. Start the lab:

   ```bash
   tld start dkr-create-macvlan-network
   ```

2. Create a `macvlan` network named `drv-macvlan-net` with `--subnet 192.168.50.0/24`, `--gateway 192.168.50.1`, and `-o parent=eth0`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 2: Create ipvlan network (`dkr-create-ipvlan-network`)

1. Start the lab:

   ```bash
   tld start dkr-create-ipvlan-network
   ```

2. Create an `ipvlan` network named `drv-ipvlan-net` with `--subnet 192.168.60.0/24`, `-o parent=eth0`, and `-o ipvlan_mode=l2`.
3. Validate your solution:

   ```bash
   tld check
   ```

### Task 3: Compare macvlan and ipvlan behavior (`dkr-compare-macvlan-and-ipvlan-behavior`)

1. Start the lab:

   ```bash
   tld start dkr-compare-macvlan-and-ipvlan-behavior
   ```

2. `drv-mac-box` is attached to `drv-cmp-macvlan` (parent `dummy0`) and `drv-ip-box` is attached to `drv-cmp-ipvlan` (parent `dummy1`).
3. Compare the MAC addresses of `dummy0` vs `drv-mac-box`'s `eth0`, and `dummy1` vs `drv-ip-box`'s `eth0`.
4. Record your findings in `$HOME/drv-labs/mac_vs_ip.txt`:
   ```text
   macvlan_unique_mac=<yes|no>
   ipvlan_shares_parent_mac=<yes|no>
   ```
5. Validate your solution:

   ```bash
   tld check
   ```

