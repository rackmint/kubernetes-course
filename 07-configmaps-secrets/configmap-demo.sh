#!/usr/bin/env bash
# Create a ConfigMap, consume it as an env var and a file, then verify what landed in the container.
set -euo pipefail
cd "$(dirname "$0")"
kubectl delete pod web --ignore-not-found >/dev/null
kubectl apply -f configmap.yaml
kubectl describe configmap web-config | head -14
echo; echo "== the equivalent command-line form (handy for files)"
echo "kubectl create configmap web-config --from-literal=LOG_LEVEL=info --from-file=motd.txt"

kubectl apply -f pod-config.yaml
kubectl wait --for=condition=ready pod/web --timeout=120s
echo; echo "== env var"; kubectl exec web -- env | grep LOG_LEVEL
echo "== file";    kubectl exec web -- cat /usr/share/nginx/html/motd.txt
echo "== the rest of the directory is untouched (subPath)"; kubectl exec web -- ls /usr/share/nginx/html
echo
echo "Note: files mounted with subPath do NOT receive later updates to the ConfigMap."
