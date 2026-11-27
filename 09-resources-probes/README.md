# 09 · Keep Workloads Healthy: Namespaces, Resources, Quotas, and Probes

A cluster is a shared pool of CPU and memory. Without guardrails one greedy workload starves its neighbors, and a hung app keeps receiving traffic. Needs a cluster.

## Namespaces

```bash
./09-resources-probes/namespaces-demo.sh      # the Pod that "vanished"; set a default namespace (and restore it)
```

Objects go into `default` unless you pass `-n NAME` or set `metadata.namespace`. Most objects are namespaced; nodes and PersistentVolumes are cluster-wide. Namespaces are the unit quotas and access rules attach to,
but alone they're an organizational boundary, not a strong security one.

## Requests and limits

[`pod-resources.yaml`](pod-resources.yaml): **requests** are what the scheduler reserves (and the guarantee); **limits** are a hard ceiling (CPU is throttled; memory over the limit is killed with `OOMKilled`).
`1000m` is one core; a limit can't be lower than its request; both are per container.

```bash
./09-resources-probes/oom-demo.sh             # a container exceeds its memory limit: OOMKilled, exit code 137
./scripts/install-metrics-server.sh           # kubectl top needs the metrics server
./09-resources-probes/top-demo.sh
```

## ResourceQuota and LimitRange

```bash
./09-resources-probes/quota-demo.sh
```

A **ResourceQuota** ([`resourcequota.yaml`](resourcequota.yaml)) caps a namespace's total; past it, Pods are rejected with "exceeded quota". When a quota covers CPU or memory, every Pod must declare those requests and limits or be rejected
([`pod-no-resources.yaml`](pod-no-resources.yaml)). A **LimitRange** ([`limitrange.yaml`](limitrange.yaml)) supplies defaults so that doesn't happen.

## Probes

```bash
./09-resources-probes/probes-demo.sh
```

| Probe | Question | On failure |
|-------|----------|-----------|
| **readiness** | should this container receive traffic? | removed from Service endpoints, **not** restarted |
| **liveness** | is it still alive? | kubelet restarts the container after enough consecutive failures |
| **startup** | holds off the other two while a slow app boots | |

Timing fields are the same for all: `initialDelaySeconds`, `periodSeconds`, `timeoutSeconds`, `failureThreshold`. Besides `httpGet`, probes can use `tcpSocket`, `exec`, or gRPC. Files: [`pod-probes.yaml`](pod-probes.yaml),
[`pod-liveness-broken.yaml`](pod-liveness-broken.yaml) (restart loop from a bad path), [`deployment-readiness.yaml`](deployment-readiness.yaml) (toggle readiness with a file).

**Keep liveness simple and about the process.** If liveness fails because a database is down, Kubernetes restarts healthy app containers for nothing and can worsen an outage; reflect dependencies in **readiness**, which also drives rolling updates.
Probe results appear in `kubectl describe pod` events, and a failing readiness probe shows as `0/1` under READY.

## Clean up

```bash
kubectl delete namespace demo
kubectl delete pod probes liveness-broken oomer --ignore-not-found; kubectl delete deployment,service ready-demo --ignore-not-found
kubectl config set-context --current --namespace=default
```
