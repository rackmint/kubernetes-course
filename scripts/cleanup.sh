#!/usr/bin/env bash
# Remove everything the guides create (default namespace objects and the demo namespace).
# Pass --cluster to delete the local cluster too.
set -uo pipefail
cd "$(dirname "$0")/.."
kubectl config set-context --current --namespace=default >/dev/null 2>&1

kubectl delete namespace demo --ignore-not-found
kubectl delete deployment web crashy broken-web config-demo ready-demo demo --ignore-not-found
kubectl delete service ready-demo --ignore-not-found
kubectl delete statefulset db --ignore-not-found
kubectl delete service web web-public db wrong-selector --ignore-not-found
kubectl delete ingress web --ignore-not-found
kubectl delete networkpolicy default-deny-ingress allow-client-to-web --ignore-not-found
kubectl delete pod web client intruder storage-demo config-demo probes liveness-broken pending-demo image-typo missing-config not-ready oomer multi-demo tmp --ignore-not-found
kubectl delete configmap web-config demo-config --ignore-not-found
kubectl delete secret db-credentials --ignore-not-found
kubectl delete pvc data static-claim --ignore-not-found
kubectl delete pvc data-db-0 data-db-1 --ignore-not-found
kubectl delete pv static-demo --ignore-not-found

if [[ "${1:-}" == "--cluster" ]]; then
  kind delete cluster --name k8s-course 2>/dev/null
  minikube delete 2>/dev/null
fi
echo "Done."
