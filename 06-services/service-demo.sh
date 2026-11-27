#!/usr/bin/env bash
# ClusterIP Service, EndpointSlices, DNS, and connection spreading.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f ../05-deployments/deployment.yaml -f service.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null

echo "== the Service"; kubectl get service web
echo; echo "== the EndpointSlice: the Pod IPs currently behind the Service"
kubectl get endpointslices -l kubernetes.io/service-name=web
echo; echo "== scale up: the slice updates by itself, the Service's address doesn't change"
kubectl scale deployment web --replicas=4 >/dev/null; kubectl rollout status deployment/web --timeout=120s >/dev/null
kubectl get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}'
kubectl scale deployment web --replicas=3 >/dev/null

echo; echo "== DNS: 'web' works from the same namespace; web.<namespace>.svc.cluster.local from anywhere"
kubectl run tmp --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- http://web | head -4
kubectl run tmp --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- http://web.default.svc.cluster.local | head -2
echo
echo "(Older tutorials use 'kubectl get endpoints web'; recent versions deprecate that API in favor of EndpointSlices.)"
