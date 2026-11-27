#!/usr/bin/env bash
# Namespaces partition a cluster. They're an organizational boundary, NOT a strong security one by themselves.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f namespace.yaml
kubectl run ns-demo --image=nginx:1.25 -n demo
echo; echo "== the Pod 'vanished'? You created it in another namespace"
kubectl get pods                      # default namespace: nothing
kubectl get pods -n demo
kubectl get pods -A | grep -E 'NAMESPACE|ns-demo'

echo; echo "== make demo your default namespace for this context (and restore it afterward!)"
kubectl config set-context --current --namespace=demo
kubectl get pods
kubectl config set-context --current --namespace=default
kubectl delete pod ns-demo -n demo
echo; echo "Most objects are namespaced (Pods, Services, ConfigMaps, Secrets); nodes and PersistentVolumes are cluster-wide. The cluster's own components live in kube-system."
