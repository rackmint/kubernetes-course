# 03 · Set Up a Local Cluster and Get Started with kubectl

You need a single-node cluster on your own machine. The kubectl commands are identical on kind, minikube, Docker Desktop's Kubernetes, and any real cluster.

## Create the cluster

```bash
./scripts/create-cluster.sh                 # kind (default); maps ports 80/443/30080 to your machine for guide 06
./scripts/create-cluster.sh minikube        # the guide's choice: minikube with the Docker driver
```

Prerequisites: Docker running, plus `kubectl` and `kind` or `minikube` (roughly 2 CPUs, 2 GB free memory, 20 GB disk for minikube). Install pages:
[minikube](https://minikube.sigs.k8s.io/docs/start/), [kind](https://kind.sigs.k8s.io/), [kubectl](https://kubernetes.io/docs/tasks/tools/).
With the Docker driver the whole node runs as a container on your machine, and Kubernetes runs your Pods in containers inside it: two layers of containers, which doesn't affect how you use the cluster.
The first start is slow because images are downloaded.

```bash
kubectl cluster-info
kubectl get nodes                           # one node, role control-plane, STATUS Ready
```

## kubeconfig and contexts

kubectl reads the cluster address and credentials from a **kubeconfig** (`~/.kube/config`); creating a cluster adds an entry. Each entry combines a cluster, a user, and optionally a default namespace into a **context**:

```bash
kubectl config get-contexts
kubectl config current-context              # check this before anything destructive: it decides which cluster you hit
kubectl config use-context kind-k8s-course  # or: minikube
```

## Everyday commands

```bash
./03-local-cluster-kubectl/kubectl-tour.sh  # read-only tour of everything below
kubectl get pods            # current namespace     |  kubectl get pods -A     # all namespaces
kubectl describe pod NAME   # details and recent events
kubectl logs NAME           # a container's output
kubectl delete pod NAME
kubectl api-resources       # every resource type the cluster knows
kubectl explain pod.spec    # built-in reference for any field
kubectl get --help          # help for any command
```

## Pause or remove it

```bash
minikube stop          # pause   |   minikube delete    # remove
kind delete cluster --name k8s-course
./scripts/cleanup.sh --cluster          # either
```
