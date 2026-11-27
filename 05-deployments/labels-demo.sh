#!/usr/bin/env bash
# Labels and selectors are how Kubernetes connects objects. Relabel one Pod and see the ReplicaSet react.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f deployment.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
echo "== labels"; kubectl get pods --show-labels
echo; echo "== query by selector"; kubectl get pods -l app=web

POD="$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')"
echo; echo "== remove the app label from $POD"
kubectl label pod "$POD" app-
sleep 4
kubectl get pods --show-labels
echo
echo "The ReplicaSet no longer counts that Pod, so it started a replacement to get back to three."
echo "The relabeled Pod still runs but nothing manages it: deleting it now."
kubectl delete pod "$POD"
