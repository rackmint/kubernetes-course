# Kubernetes Course: Example Repository

Hands-on examples for the **Kubernetes** course at **https://rackmint.com/learn/kubernetes/**.

The course covers Kubernetes from the ground up: what it is and why, how a cluster works, setting up a local cluster and using kubectl, writing manifests, Deployments and rollouts, Services and networking,
configuration with ConfigMaps and Secrets, persistent storage, resources/quotas/probes, and a repeatable method for debugging failing Pods. This repository contains the manifests and scripts from every guide,
including **deliberately broken ones**, so you can run and break things instead of copying snippets from the page. Read the guide first; use this repo to follow along.

## What's inside

| Folder | Course guide | What you'll run |
|--------|--------------|-----------------|
| [`01-what-is-kubernetes`](01-what-is-kubernetes) | What Kubernetes Is and the Problems It Solves | Delete a Pod and watch the declarative model bring it back |
| [`02-architecture`](02-architecture) | How a Kubernetes Cluster Works | A tour of your cluster's components; trace `kubectl apply` via events |
| [`03-local-cluster-kubectl`](03-local-cluster-kubectl) | Set Up a Local Cluster and Get Started with kubectl | kind or minikube, contexts, the everyday commands |
| [`04-first-manifest`](04-first-manifest) | Write Your First Kubernetes Manifest | A Pod, multi-object files, broken manifests and their errors |
| [`05-deployments`](05-deployments) | Deployments: Scaling, Self-Healing, and Rolling Updates | Labels, scaling, rolling updates, rollback |
| [`06-services`](06-services) | Services: Stable Networking for Ephemeral Pods | ClusterIP, NodePort, Ingress, NetworkPolicy (with an enforcement check) |
| [`07-configmaps-secrets`](07-configmaps-secrets) | Configuration: ConfigMaps and Secrets | Env vars and files, the mount trap, base64, config updates |
| [`08-persistent-storage`](08-persistent-storage) | Persistent Storage: Volumes, PersistentVolumes, and Claims | PVCs that survive Pod deletion, StatefulSets, static PVs |
| [`09-resources-probes`](09-resources-probes) | Keep Workloads Healthy | Requests/limits, quotas, probes, OOMKilled |
| [`10-debug-a-failing-pod`](10-debug-a-failing-pod) | Debug a Failing Pod | Seven failure modes to break on purpose, a triage script, a request-path checklist |
| [`scripts`](scripts) | (all) | Create a cluster, install an ingress controller and metrics server, clean up |

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) running, plus `kubectl` and either [kind](https://kind.sigs.k8s.io/) or [minikube](https://minikube.sigs.k8s.io/docs/start/) (about 2 CPUs and 2 GB free memory).
- `curl`. Guide 06's Ingress and guide 09's `kubectl top` need an ingress controller and metrics server; scripts install them.
- Everything is local and disposable: **use a throwaway cluster, not one you care about.** Always check `kubectl config current-context` first.

## Quick start

```bash
git clone https://github.com/<your-org>/kubernetes-course.git
cd kubernetes-course

./scripts/create-cluster.sh                       # kind (or: ./scripts/create-cluster.sh minikube)
kubectl get nodes

./01-what-is-kubernetes/declarative-demo.sh       # delete a Pod, watch it come back
```

Then work through the guides in order using each folder's README.

## Good to know

- **Names are reused.** Several guides create a Pod or Deployment called `web` (and the Service `web` selects `app=web`). Clean up between guides: each README ends with a Clean-up section, or run `./scripts/cleanup.sh`.
- **Works on kind or minikube.** Where they differ (NodePort access, Ingress, `kubectl top`) the scripts detect the context and say what to do.
- **NetworkPolicy needs a CNI that enforces it.** `06-services/netpol-test.sh` checks whether yours really blocks the "intruder" and tells you if it silently ignores the policies.
- **Secrets here are fake**, and base64 is not encryption (guide 07). Don't commit real values.
- **Image tags** (`nginx:1.25`/`1.26`, `busybox:1.36`, `polinux/stress`, `ealen/echo-server:0.9.2`) are pinned for reproducibility but not verified here; substitute any you can't pull.
- **Check API versions** with `kubectl api-resources` / `kubectl explain` if a manifest is rejected on a much newer cluster (guide 04).

## Validating

```bash
./scripts/validate.sh      # YAML and shell syntax (kubeconform too, if installed)
```

## Cleaning up

```bash
./scripts/cleanup.sh               # delete everything the guides create
./scripts/cleanup.sh --cluster     # ...and the local cluster
```

## Feedback

Found a mistake or something that doesn't work? Open an issue or pull request, or send feedback
through the course at https://rackmint.com/learn/kubernetes/.

## License

[MIT](LICENSE)
