#!/usr/bin/env bash
# A container that exceeds its memory limit is OOMKilled and restarted.
set -uo pipefail
cd "$(dirname "$0")"
kubectl delete pod oomer --ignore-not-found >/dev/null
kubectl apply -f pod-oomkilled.yaml
sleep 20
kubectl get pod oomer
echo; kubectl describe pod oomer | grep -E 'Last State|Reason|Exit Code|Restart Count' | head -6
echo; echo "Reason: OOMKilled, exit code 137. Raise the memory limit, or fix the leak."
echo "Clean up: kubectl delete pod oomer"
