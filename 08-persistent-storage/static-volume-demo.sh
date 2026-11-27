#!/usr/bin/env bash
# Static provisioning with a hostPath PV, and reclaim policy Retain.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f pv-static.yaml
sleep 3
kubectl get pv static-demo
kubectl get pvc static-claim
echo; echo "Delete the claim, and the PV is kept (Retain) in state Released: the data stays on the node."
kubectl delete pvc static-claim
sleep 2
kubectl get pv static-demo
echo; echo "Clean up: kubectl delete pv static-demo"
