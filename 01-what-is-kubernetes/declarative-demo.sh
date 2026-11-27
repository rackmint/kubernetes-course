#!/usr/bin/env bash
# The declarative model in 20 seconds: you declare "3 replicas"; controllers make it so, and keep it so.
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f 05-deployments/deployment.yaml
kubectl rollout status deployment/web --timeout=120s
echo; echo "== desired: 3 replicas"; kubectl get pods -l app=web

VICTIM="$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')"
echo; echo "== delete one Pod ($VICTIM): the Deployment says three should exist, so a controller replaces it"
kubectl delete pod "$VICTIM" --wait=false
sleep 5
kubectl get pods -l app=web
echo; echo "You never told Kubernetes HOW to recover; you declared the state you want and it reconciles toward it."
echo "Clean up: kubectl delete deployment web"
