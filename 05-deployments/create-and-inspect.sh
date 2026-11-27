#!/usr/bin/env bash
# Deployment -> ReplicaSet -> Pods. Needs a cluster.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f deployment.yaml
kubectl rollout status deployment/web --timeout=120s
echo; kubectl get deployment,replicaset,pods -l app=web
echo; echo "One Deployment, one ReplicaSet named after it plus a hash, three Pods named after the ReplicaSet."
echo; echo "== a selector that doesn't match its template is rejected"
kubectl apply -f selector-mismatch.yaml 2>&1 | head -3 || true
