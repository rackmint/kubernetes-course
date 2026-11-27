#!/usr/bin/env bash
# An Ingress only describes rules: an ingress CONTROLLER must be running to act on them (guide 06).
set -euo pipefail
if kubectl config current-context | grep -q minikube; then
  minikube addons enable ingress
else
  kubectl apply -f https://kind.sigs.k8s.io/examples/ingress/deploy-ingress-nginx.yaml
fi
kubectl wait --namespace ingress-nginx --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller --timeout=180s
echo "Ingress controller ready."
