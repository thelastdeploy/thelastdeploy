## Bridge Network Driver Architecture

The **bridge** driver is Docker's default single-host network driver. It creates a virtual Layer-2 switch inside the Linux kernel so containers on the same host can communicate with each other while remaining isolated from the host's physical network.

---

## 1. How a Docker Bridge Works Under the Hood

When Docker creates a bridge network, it sets up three kernel networking primitives:

1. **Linux Bridge Interface**: `docker0` for the default bridge, or `br-<network-id>` for user-defined bridges.
2. **Virtual Ethernet (`veth`) Pairs**: Each container gets an `eth0` interface inside its network namespace, paired with a `veth*` interface plugged into the bridge on the host.
3. **NAT & Filtering (`iptables`)**: Outbound traffic from containers is masqueraded behind the host IP, while cross-bridge traffic between separate user-defined bridges is blocked by default.

```text
+--------------------+          +--------------------+
| Container A (eth0) |          | Container B (eth0) |
+---------+----------+          +---------+----------+
          | vethA                         | vethB
          +---------------+---------------+
                          |
                 +--------+--------+
                 |  br-<net-id>    |  (Embedded DNS: 127.0.0.11)
                 +--------+--------+
                          | iptables NAT
                          v
                    Host eth0 / Internet
```

---

## 2. Embedded DNS on User-Defined Bridges

Containers attached to a **user-defined** bridge automatically use Docker's embedded DNS server at `127.0.0.11` (configured in `/etc/resolv.conf` inside the container). This enables automatic service discovery by container name.

