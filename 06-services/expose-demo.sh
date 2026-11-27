#!/usr/bin/env bash
# NodePort and LoadBalancer: exposing a Service outside the cluster.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f ../05-deployments/deployment.yaml -f service-nodeport.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
kubectl get service web-public

if kubectl config current-context | grep -q minikube; then
  echo; echo "minikube (Docker driver): the node IP often isn't reachable from your laptop, so let minikube open it:"
  echo "  minikube service web-public --url"
  echo "For type: LoadBalancer on minikube, run 'minikube tunnel' in another terminal."
else
  echo; echo "kind: port 30080 is mapped to your machine (scripts/kind-config.yaml)"
  curl -s -o /dev/null -w 'http://localhost:30080 -> HTTP %{http_code}\n' http://localhost:30080
fi
echo
echo "Each type builds on the one before: ClusterIP -> NodePort (+ a port on every node) -> LoadBalancer (+ an external load balancer; automatic on clouds, MetalLB on bare metal)."
