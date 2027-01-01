---
title: "Intermediate Labs Catalog"
description: "Multi-step networking, reverse proxy, and Kubernetes debugging labs."
section: "Labs"
---

## Intermediate Challenges

Intermediate labs test multi-step configuration, service diagnostics, and log analysis across real system components:

* **Fix a Broken Reverse Proxy (`nginx-fix-reverse-proxy`):** Run `nginx -t` to diagnose a configuration syntax error, repair the `proxy_pass` upstream target, and restore Nginx reverse proxy routing. *(Track: Nginx · Module: `nginx-reverse-proxy`)*
* **Create a Custom Bridge Network (`dkr-create-bridge-network`):** Create and inspect a custom Docker bridge network (`custom-bridge-net`) for isolated container networking. *(Track: Docker · Module: `docker-networking`)*
* **Debug CrashLoopBackOff (`k8s-debug-crashloopbackoff`):** Inspect Kubernetes Pod logs (`kubectl logs`) for a failing workload (`crashing-app`) to identify the root-cause fatal error code. *(Track: Kubernetes · Module: `k8s-troubleshooting`)*

## Running an Intermediate Lab

```bash
# Browse synced labs or start a challenge directly
tld list
tld start nginx-fix-reverse-proxy

# Re-enter the active lab shell if needed
tld attach

# Validate your fix and tear down the container
tld check
tld stop
```

Ready for production-grade incident response? Explore the [Advanced Labs Catalog](/docs/labs/advanced).