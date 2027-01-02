---
title: "Kubernetes Explained"
description: "Core API objects, pod lifecycles, service routing, and control plane architecture."
section: "Learn"
---

## What Kubernetes Does

Kubernetes (k8s) is a container orchestration platform. While Docker manages individual containers on a single host machine, Kubernetes manages container clusters across multiple compute nodes, handling scheduling, self-healing, scaling, and load balancing.

---

## Core API Objects

### Pod
The smallest execution unit in Kubernetes. A Pod wraps one or more co-located containers that share network namespaces, IP addresses, and storage volumes.

### Deployment
A declarative spec managing Pod replicas. When you update a Deployment container image, Kubernetes performs a rolling update, spawning new Pods before terminating old ones.

### Service
A stable network abstraction (`ClusterIP`, `NodePort`, `LoadBalancer`) providing a static virtual IP and DNS name for dynamic sets of Pods matching a label selector.

### ConfigMap
Stores non-sensitive configuration data as key-value pairs so learners and operators can decouple application settings from container images.

---

## Control Plane & Node Components

```mermaid
graph TD
    subgraph Control Plane
        API["kube-apiserver"]
        ETCD[("etcd")]
        SCHED["kube-scheduler"]
        API <--> ETCD
        ETCD <--> SCHED
    end

    subgraph Worker Node
        KUBELET["kubelet"]
        CR["containerd"]
        PROXY["kube-proxy"]
        KUBELET <--> CR
        CR <--> PROXY
    end

    API <--> KUBELET
```

* **kube-apiserver:** REST API gateway exposing the cluster interface to `kubectl` and internal components.
* **etcd:** Distributed key-value store holding cluster state and configuration resources.
* **kubelet:** Worker node agent verifying that containers declared in PodSpecs are running and healthy.
* **kube-proxy:** Network proxy managing iptables or IPVS rules for Service IP routing.

---

## Essential `kubectl` Diagnostic Commands

```bash
# List Pods and their current status
kubectl get pods

# Inspect events, exit codes, and configuration for a Pod
kubectl describe pod <pod-name>

# View container logs (add --previous if the container crashed and restarted)
kubectl logs <pod-name>
```

---

## Practice in TLD

Hands-on Kubernetes labs run inside a local cluster sandbox (`tld-kind`) in the **Kubernetes & Cloud Native** track ([Learning Paths](/docs/labs/learning-paths), [Beginner Labs](/docs/labs/beginner), [Intermediate Labs](/docs/labs/intermediate)):

* `k8s-create-configmap` — Create and inspect a `ConfigMap` (`app-config`) using `kubectl`.
* `k8s-debug-crashloopbackoff` — Inspect logs from a failing Pod (`crashing-app`) to uncover the root-cause error.

```bash
tld login
tld sync --all
tld list k8s
tld start k8s-create-configmap
tld attach    # Re-enter the active lab shell
tld check     # Validate your solution
tld stop      # Clean up the lab container
```

Or run `tld` with no arguments to browse Kubernetes labs in the interactive TUI.