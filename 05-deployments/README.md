# 05 · Deployments: Scaling, Self-Healing, and Rolling Updates

A bare Pod that dies stays dead. A **Deployment** keeps N copies running and handles updates: it creates a **ReplicaSet**, which creates the Pods. The Deployment adds controlled updates and version history. Needs a cluster.

```bash
./05-deployments/create-and-inspect.sh       # Deployment -> ReplicaSet -> Pods
```

Open [`deployment.yaml`](deployment.yaml): there are two `metadata` sections (the Deployment's, and the Pod template's), and the `selector` must match the template's labels
([`selector-mismatch.yaml`](selector-mismatch.yaml) is rejected for exactly that).

## Labels and selectors

```bash
./05-deployments/labels-demo.sh              # relabel a Pod: the ReplicaSet starts a replacement; the orphan runs unmanaged
```

## Scale and self-healing

```bash
./05-deployments/scale-and-heal.sh
kubectl get pods -w                           # in another terminal while you delete a Pod
```

## Rolling update, history, rollback

```bash
./05-deployments/rollout-demo.sh
```

A change to the Pod template (the image) creates a second ReplicaSet, scaled up gradually while the old one scales down, so some Pods are always serving. Defaults: up to 25% extra (`maxSurge`) and 25% unavailable (`maxUnavailable`).
[`deployment-rollout-tuned.yaml`](deployment-rollout-tuned.yaml) sets `maxSurge: 1, maxUnavailable: 0`. Changing the replica count is not a rollout.

```bash
kubectl rollout history deployment/web
kubectl rollout undo deployment/web                       # previous revision
kubectl rollout undo deployment/web --to-revision=1
```

`revisionHistoryLimit` (default 10) controls how many old ReplicaSets are kept. If your manifests are in Git and a tool applies them, **revert the commit** instead of `rollout undo`.

## Clean up

```bash
kubectl delete deployment web
```
