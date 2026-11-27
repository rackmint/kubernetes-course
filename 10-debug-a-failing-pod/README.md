# 10 · Debug a Failing Pod: describe, logs, exec, and port-forward

A repeatable order: read the status, ask for events, read the logs, get inside the container, then trace the network path. Each failure below is a manifest you can break on purpose. Needs a cluster.

```bash
./10-debug-a-failing-pod/break.sh crashloop        # create a failing workload, wait, show the symptom and a hint
./10-debug-a-failing-pod/triage.sh <pod-name>      # the whole checklist, in order
```

## 1. Read the status

`kubectl get pods -o wide`. What each state means and the first place to look:

| Status | Usually means | Reproduce | Look at |
|--------|---------------|-----------|---------|
| **Pending** | not scheduled: not enough CPU/memory, quota exhausted, volume can't bind | `break.sh pending` | `describe` Events |
| **ContainerCreating** (stuck) | missing volume, or slow image pull | | `describe` Events |
| **ErrImagePull / ImagePullBackOff** | typo in the image, or missing registry credentials | `break.sh image-pull` | `describe` Events |
| **CrashLoopBackOff** | the app starts and exits; restarted with growing delays | `break.sh crashloop` | `kubectl logs --previous` |
| **CreateContainerConfigError** | references a ConfigMap/Secret/key that doesn't exist | `break.sh missing-config` | `describe` Events |
| **Running, READY 0/1** | failing readiness probe | `break.sh not-ready` | `describe` Events |
| **OOMKilled** (in `describe`) | exceeded its memory limit | `break.sh oom` | `describe` Last State |

## 2. Ask Kubernetes why: describe and events

`kubectl describe pod NAME`: the **Events** section at the bottom reads like a timeline (`Scheduled`, `Pulling`, `Failed`, `BackOff`), and messages such as `0/3 nodes are available: insufficient cpu` or
`Failed to pull image "ngnix:1.25"` usually name the problem outright. Higher up: each container's `State` and `Last State` (exit codes, reasons). Namespace-wide: `kubectl get events --sort-by=.metadata.creationTimestamp`.

## 3. Read the container's output

```bash
kubectl logs POD                    kubectl logs POD -c CONTAINER       kubectl logs POD --all-containers
kubectl logs POD --previous         # the last crashed instance: what you need for a crash loop
kubectl logs POD -f --since=10m --tail=100
./10-debug-a-failing-pod/break.sh crashloop && kubectl logs deployment/crashy --previous     # fatal: DB_URL is not set
```

Logs belong to the Pod: when it's deleted or replaced they're cleaned up with it. For history you need a log collector (Fluentd, Fluent Bit) shipping somewhere durable.

## 4. Get inside

```bash
./10-debug-a-failing-pod/debug-tools-demo.sh        # exec, port-forward, cp, and kubectl debug
```

`exec` runs a command, `port-forward` connects a local port to a Pod/Service port, `cp` copies files. Minimal images often have no shell or `curl`: `kubectl debug -it POD --image=busybox:1.36 --target=CONTAINER`
attaches a temporary container sharing the Pod's namespaces. Changes inside a running container are lost when the Pod is replaced: investigate with `exec`, fix in the image, manifest, or ConfigMap.

## 5. Work backwards through the request path

If the Pod looks healthy but the app isn't reachable:

```bash
./10-debug-a-failing-pod/break.sh service-selector-mismatch          # a healthy Deployment behind a Service with the wrong selector
./10-debug-a-failing-pod/request-path-checklist.sh wrong-selector    # walks steps 1 to 7 and flags the problem
```

1. Pods running and `READY`? 2. Service selector matches the Pods' labels? 3. Service has endpoints (EndpointSlice lists Pod IPs)? 4. Ports match (`targetPort` = the port the container listens on)?
5. Works from another Pod (tests DNS and the Service)? 6. A NetworkPolicy blocking it? 7. The Ingress or external load balancer in front?
Each step narrows the problem to one layer, which beats guessing.

## Clean up

```bash
kubectl delete -f 10-debug-a-failing-pod/ --ignore-not-found
kubectl delete pod oomer --ignore-not-found
```
