#!/usr/bin/env bash
# HTTP routing by host through an ingress controller.
set -euo pipefail
cd "$(dirname "$0")"
kubectl get pods -n ingress-nginx >/dev/null 2>&1 || { echo "No ingress controller: ../scripts/install-ingress.sh first" >&2; exit 1; }
kubectl apply -f ../05-deployments/deployment.yaml -f service.yaml -f ingress.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
sleep 5
kubectl get ingress web

if kubectl config current-context | grep -q minikube; then
  IP="$(minikube ip)"; echo "minikube ingress at $IP (with the Docker driver you may need 'minikube tunnel' and 127.0.0.1)"
else
  IP=127.0.0.1
fi
echo; echo "== Host header web.example.local routes to the web Service"
curl -s -H 'Host: web.example.local' "http://$IP/" | head -4
echo; echo "== another host has no rule: the controller's default backend answers"
curl -s -o /dev/null -w 'HTTP %{http_code}\n' -H 'Host: other.example.local' "http://$IP/"
