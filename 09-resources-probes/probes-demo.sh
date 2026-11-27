#!/usr/bin/env bash
# Readiness vs liveness, and what each failure looks like.
set -uo pipefail
cd "$(dirname "$0")"
step() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

step "healthy probes: READY 1/1"
kubectl apply -f pod-probes.yaml >/dev/null
kubectl wait --for=condition=ready pod/probes --timeout=120s >/dev/null
kubectl get pod probes

step "a BROKEN liveness probe: nginx is fine, Kubernetes keeps restarting it"
kubectl apply -f pod-liveness-broken.yaml >/dev/null
sleep 25
kubectl get pod liveness-broken
kubectl describe pod liveness-broken | grep -iE 'liveness|restart count' | head -4

step "readiness: fail it on purpose, the Pod leaves the Service's endpoints but is NOT restarted"
kubectl apply -f deployment-readiness.yaml >/dev/null
kubectl rollout status deployment/ready-demo --timeout=120s >/dev/null
POD="$(kubectl get pods -l app=ready-demo -o jsonpath='{.items[0].metadata.name}')"
echo "endpoints before:"; kubectl get endpointslices -l kubernetes.io/service-name=ready-demo -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]} ready={.conditions.ready}{"\n"}{end}'
kubectl exec "$POD" -- rm /tmp/ready
sleep 8
echo; kubectl get pods -l app=ready-demo        # one Pod READY 0/1, RESTARTS 0
echo "endpoints after:"; kubectl get endpointslices -l kubernetes.io/service-name=ready-demo -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]} ready={.conditions.ready}{"\n"}{end}'
echo "restore it: kubectl exec $POD -- touch /tmp/ready"
kubectl exec "$POD" -- touch /tmp/ready

echo
echo "Keep LIVENESS checks simple and about the process itself: if one fails because a database is down, Kubernetes restarts healthy app containers for nothing and can worsen an outage."
echo "Reflect dependencies in READINESS. Readiness also drives rolling updates (new Pods count as available only once ready)."
echo "Clean up: kubectl delete pod probes liveness-broken; kubectl delete deployment,service ready-demo"
