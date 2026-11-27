# 02 · How a Kubernetes Cluster Works: Control Plane and Nodes

```bash
./02-architecture/explore-cluster.sh       # the components of YOUR cluster
./02-architecture/trace-request.sh         # kubectl apply -> running container, via the events
```

## Components

| Where | Component | Job |
|-------|-----------|-----|
| control plane | **kube-apiserver** | the front door: authenticates, validates, the only component that reads/writes etcd |
| | **etcd** | consistent key-value store of all cluster state: the cluster's memory: back it up |
| | **kube-scheduler** | picks a node for each Pod that doesn't have one |
| | **kube-controller-manager** | runs the controllers (Deployment, ReplicaSet, Node, ...) |
| | cloud-controller-manager | cloud-provider integration (load balancers, nodes), cloud only |
| each node | **kubelet** | makes sure the node's assigned Pods' containers run and are healthy |
| | **container runtime** | runs containers (containerd or CRI-O; Docker Engine no longer, since 1.24, but Docker-built images still run: OCI) |
| | **kube-proxy** | network rules so Service addresses reach the right Pods |
| | network plugin (CNI) | Pod IPs and cross-node connectivity |

## The journey of `kubectl apply`

1. kubectl sends the manifest to the API server over HTTPS. 2. It authenticates, authorizes, validates, stores in etcd. 3. The Deployment controller creates a ReplicaSet; the ReplicaSet controller creates Pod objects (not yet on a node).
4. The scheduler assigns each Pod a node. 5. The kubelet on that node tells the runtime to pull the image and start containers. 6. The kubelet reports status back; `kubectl get pods` reads it.

`trace-request.sh` shows each step as events (`Scheduled`, `Pulling`, `Pulled`, `Created`, `Started`). Components never call each other directly: each watches the API server and reacts,
which is why you can restart most of them without losing anything.

## What this means in practice

The API server is the choke point (secure and size it). etcd health is cluster health. Failures are expected: a dead node or deleted Pod is just a difference between desired and actual state that a controller will fix.
In a single-control-plane cluster, losing the control plane means you can't *change* anything, though running workloads usually keep running for a while.
