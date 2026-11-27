#!/usr/bin/env bash
# kubectl top needs the metrics server (guide 09). Without it: "Metrics API not available".
set -euo pipefail
if kubectl config current-context | grep -q minikube; then
  minikube addons enable metrics-server
else
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
  # kind's kubelet certificates aren't signed for metrics-server: lab-only workaround
  kubectl patch deployment metrics-server -n kube-system --type=json \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'
fi
kubectl rollout status deployment/metrics-server -n kube-system --timeout=180s
echo "Give it ~30 seconds to collect data, then: kubectl top nodes"
