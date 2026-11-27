#!/usr/bin/env bash
# Scale, and watch self-healing. Needs a cluster.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f deployment.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null

echo "== scale to 5"; kubectl scale deployment web --replicas=5
sleep 5; kubectl get pods -l app=web
echo; echo "== delete a Pod: a replacement appears"
kubectl delete pod "$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')" --wait=false
sleep 4; kubectl get pods -l app=web
echo
echo "kubectl scale leaves your FILE out of date (it says 3). To change the count for good, edit replicas in the manifest and apply again."
echo "You can't get rid of the Pods by deleting them: they come back. Delete the Deployment, or scale to zero."
kubectl apply -f deployment.yaml >/dev/null   # back to the file's 3
