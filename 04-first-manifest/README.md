# 04 · Write Your First Kubernetes Manifest

Everything you create is an object described in a manifest. Needs a cluster.

## YAML in five minutes

A **map** is `key: value` pairs (indentation = nesting); a **list** is items starting with a dash. Spaces, never tabs; wrong indentation is the most common cause of a manifest that won't apply.
`---` separates several objects in one file. See [`yaml-basics.yaml`](yaml-basics.yaml) (not a Kubernetes object): what are `app`, `labels`, and `ports`?

## Anatomy: `apiVersion`, `kind`, `metadata`, `spec`

[`pod.yaml`](pod.yaml) is a minimal Pod. Kubernetes adds `status` (actual state); you don't write it. `containers` is a list, so a Pod could run several.

```bash
kubectl apply -f 04-first-manifest/pod.yaml
kubectl get pods                         # READY 1/1 is healthy; RESTARTS climbing means something keeps killing the container
kubectl describe pod web                 # recent events at the bottom: the first place to look when something is wrong
kubectl get pod web -o yaml              # the same object with status filled in
kubectl delete -f 04-first-manifest/pod.yaml
```

`apply` is declarative (create if missing, update if present: edit the file and apply again); `kubectl create -f` fails if the object exists.
Try several objects in one file: [`multi-object.yaml`](multi-object.yaml) (a ConfigMap and a Pod that reads it; `kubectl logs multi-demo`).

## Don't write from scratch; get the apiVersion right

```bash
./04-first-manifest/generate-manifest.sh           # --dry-run=client -o yaml; api-resources; explain
```

Pods are `v1`, Deployments `apps/v1`, Ingresses `networking.k8s.io/v1`. The wrong one (or a version a newer cluster removed) gives `no matches for kind "X" in version "Y"`, which matters most when you upgrade a cluster.

## Break it on purpose

```bash
./04-first-manifest/try-broken.sh
```

| File | What you learn |
|------|----------------|
| [`broken/bad-indent.yaml`](broken/bad-indent.yaml) | indentation errors |
| [`broken/wrong-api-version.yaml`](broken/wrong-api-version.yaml) | `apps/v1` isn't for Pods |
| [`broken/wrong-kind-case.yaml`](broken/wrong-kind-case.yaml) | `kind` is case-sensitive |
| [`broken/image-typo.yaml`](broken/image-typo.yaml) | valid manifest, runtime failure (`ErrImagePull`): check `image` twice |

## Imperative vs declarative

`kubectl run` / `kubectl create` are **imperative** (do this now): quick for experiments and exams. Manifests applied with `kubectl apply -f` are **declarative**: files you can keep in Git, review, and
reapply. That's what you want for anything real, and the idea GitOps tools (Argo CD, Flux) take to its conclusion.

## Clean up

```bash
kubectl delete pod web multi-demo image-typo --ignore-not-found; kubectl delete configmap demo-config --ignore-not-found
```
