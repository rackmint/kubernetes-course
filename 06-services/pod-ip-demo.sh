#!/usr/bin/env bash
# The problem Services solve: Pod IPs change when Pods are replaced.
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f 05-deployments/deployment.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
echo "== Pod IPs now"; kubectl get pods -l app=web -o wide
kubectl delete pod "$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')" --wait=false >/dev/null
sleep 6
echo; echo "== after deleting one: the replacement has a different IP (maybe a different node)"
kubectl get pods -l app=web -o wide
echo; echo "Anything with the old address hard-coded is now broken. A Service is the stable address in front of this changing set."
