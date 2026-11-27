#!/usr/bin/env bash
# Pod looks healthy but the app isn't reachable? Work backwards through the request path, inside out.
# Usage: ./request-path-checklist.sh <service-name>
set -uo pipefail
SVC="${1:?service name}"
section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

LABELS="$(kubectl get service "$SVC" -o go-template='{{range $k,$v := .spec.selector}}{{$k}}={{$v}},{{end}}' 2>/dev/null | sed 's/,$//')"

section "1. are the Pods running and READY?"
kubectl get pods --show-labels

section "2. does the Service selector match the Pods' labels?   selector: ${LABELS:-<none>}"
kubectl get pods -l "$LABELS" 2>&1 | head -6
[[ -n "$LABELS" ]] && [[ -z "$(kubectl get pods -l "$LABELS" --no-headers 2>/dev/null)" ]] && echo ">> NO Pods match the selector: fix the Service selector or the Pod labels."

section "3. does the Service have endpoints?"
kubectl get endpointslices -l "kubernetes.io/service-name=$SVC"
kubectl get endpointslices -l "kubernetes.io/service-name=$SVC" -o jsonpath='{range .items[*]}{.endpoints[*].addresses}{"\n"}{end}' | grep -q . || echo ">> EMPTY: selector mismatch, or no ready Pods."

section "4. do the ports match? Service targetPort must be what the container listens on"
kubectl get service "$SVC" -o jsonpath='service port={.spec.ports[0].port} targetPort={.spec.ports[0].targetPort}{"\n"}'
kubectl get pods -l "$LABELS" -o jsonpath='{range .items[*]}{.metadata.name}: containerPorts={.spec.containers[*].ports[*].containerPort}{"\n"}{end}' 2>/dev/null

section "5. does it work from another Pod? (tests DNS and the Service, ruling out anything outside the cluster)"
kubectl run tmp --rm -it --restart=Never --image=busybox:1.36 -- wget -qO- -T 4 "http://$SVC" 2>&1 | head -4

section "6. could a NetworkPolicy be blocking it?"
kubectl get networkpolicy

section "7. finally, the Ingress or external load balancer in front of it"
kubectl get ingress 2>&1 | head -5
