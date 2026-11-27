# 08 · Persistent Storage: Volumes, PersistentVolumes, and Claims

A container's filesystem lasts only as long as the container. Databases and uploads need storage that outlives the Pod. Needs a cluster with a default StorageClass (kind and minikube both have one).

```text
Container ─ mountPath ─▶ Pod volume ─▶ PVC ─ binds to ─▶ PV ─▶ real storage
                                                        ▲
                                      StorageClass creates PVs on demand
```

| Object | Role |
|--------|------|
| **StorageClass** | a kind of storage and how to create it on demand (dynamic provisioning) |
| **PersistentVolume (PV)** | an actual piece of storage |
| **PersistentVolumeClaim (PVC)** | a request for storage; binds to exactly one PV |
| **Pod** | references the *claim*, never the PV |

## Request storage and prove persistence

```bash
./08-persistent-storage/persistence-demo.sh     # claim -> bind -> write a file -> delete the Pod -> recreate -> the file survived
```

Files: [`pvc.yaml`](pvc.yaml), [`pod-storage.yaml`](pod-storage.yaml). A claim `Pending` isn't necessarily an error: some storage classes wait until a Pod uses it.

## Access modes, reclaim policy, static volumes

- **`ReadWriteOnce`**: read-write by a single *node* (several Pods on that node can share it); `ReadOnlyMany` / `ReadWriteMany`: many nodes, if the storage supports it; `ReadWriteOncePod`: a single Pod.
- **Reclaim policy**: dynamically provisioned volumes usually default to `Delete` (deleting the claim deletes the data); use `Retain` to keep it.
- **Static provisioning**: an admin creates PVs by hand ([`pv-static.yaml`](pv-static.yaml), a `hostPath` PV: single-node demos only).

```bash
./08-persistent-storage/static-volume-demo.sh
```

## Databases and StatefulSets

Deployment replicas are interchangeable; most databases aren't. A **StatefulSet** gives each Pod a stable identity (`db-0`, `db-1`), starts and updates them in order, and creates a separate PVC per replica from `volumeClaimTemplates`.

```bash
./08-persistent-storage/statefulset-demo.sh     # delete db-0: it returns as db-0 and re-attaches the SAME claim and data
```

A StatefulSet handles identity and storage, **not data replication**: keeping replicas consistent is the database's job, which is why databases on Kubernetes are harder than stateless services.
Many teams use a managed database or a database operator, keeping stateless apps in the cluster. Deleting a StatefulSet does not delete its PVCs.

## Clean up

```bash
kubectl delete pod storage-demo --ignore-not-found; kubectl delete pvc data static-claim --ignore-not-found
kubectl delete statefulset db --ignore-not-found; kubectl delete service db --ignore-not-found
kubectl delete pvc data-db-0 data-db-1 --ignore-not-found; kubectl delete pv static-demo --ignore-not-found
```
