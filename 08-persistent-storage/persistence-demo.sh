#!/usr/bin/env bash
# Prove persistence: write a file, DESTROY the Pod, recreate it, and read the file back.
set -euo pipefail
cd "$(dirname "$0")"
echo "== StorageClasses in this cluster"; kubectl get storageclass
kubectl apply -f pvc.yaml
echo; echo "== the claim (Pending is NOT necessarily an error: some classes wait until a Pod uses the claim)"
kubectl get pvc data

kubectl apply -f pod-storage.yaml
kubectl wait --for=condition=ready pod/storage-demo --timeout=120s
echo; kubectl get pvc,pv

echo; echo "== write a file, delete the Pod, recreate it"
kubectl exec storage-demo -- sh -c 'echo persisted > /data/proof.txt'
kubectl delete pod storage-demo
kubectl apply -f pod-storage.yaml
kubectl wait --for=condition=ready pod/storage-demo --timeout=120s
echo "the new Pod is a completely different container, but the claim (and its data) was reattached:"
kubectl exec storage-demo -- cat /data/proof.txt

echo; echo "== reclaim policy of the dynamically provisioned PV (usually Delete: deleting the claim DELETES the data)"
kubectl get pv -o custom-columns=NAME:.metadata.name,CLAIM:.spec.claimRef.name,RECLAIM:.spec.persistentVolumeReclaimPolicy,CLASS:.spec.storageClassName
echo "Kubernetes does not back this data up for you: that remains your job."
