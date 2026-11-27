# 01 · What Kubernetes Is and the Problems It Solves

Conceptual guide. Containers package an app with its libraries so it runs the same everywhere, and they're cheap to replace. The trouble starts when you run them yourself:
the host fills up, containers die unnoticed, the host itself fails. Kubernetes takes over those jobs.

| Problem without an orchestrator | What Kubernetes provides |
|---------------------------------|--------------------------|
| host runs out of CPU/memory | scheduling across many machines |
| containers die and nobody notices | self-healing: restart, reschedule |
| the host fails | high availability: replicas on different nodes |
| load changes | scaling, by hand or automatically |
| state is lost | cluster state in etcd, which you can back up |

**Vocabulary:** a **Pod** is the smallest thing Kubernetes runs (one or more containers sharing network and storage); a **node** is a machine that runs Pods; a **cluster** is nodes managed as one pool
(a *control plane* plus *worker nodes*).

## See the declarative model

You don't tell Kubernetes which steps to take; you describe the state you want, and controllers reconcile toward it. Needs a cluster (guide 03 sets one up):

```bash
./scripts/create-cluster.sh                      # kind (or: ./scripts/create-cluster.sh minikube)
./01-what-is-kubernetes/declarative-demo.sh      # delete a Pod, watch it come back
```

## What Kubernetes doesn't do

It doesn't build images or test code (CI's job), doesn't back up your application's data, doesn't encrypt Secrets by default, and isn't hardened for production out of the box.
It's a large system with a real learning curve, which is why you practice on a local cluster first.

## Clean up

```bash
kubectl delete deployment web
```
