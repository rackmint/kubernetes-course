#!/usr/bin/env bash
# NetworkPolicy: default-deny, then allow only role=client. The important part: TEST that a denied connection is really blocked.
# Network policies are only enforced if the CNI supports them (Calico, Cilium, ...). Some minimal local setups accept the objects but ignore them.
set -uo pipefail
cd "$(dirname "$0")"
kubectl apply -f ../05-deployments/deployment.yaml -f service.yaml -f test-pods.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
kubectl wait --for=condition=ready pod/client pod/intruder --timeout=120s >/dev/null
probe() { kubectl exec "$1" -- wget -qO- -T 3 http://web >/dev/null 2>&1 && echo "ALLOWED" || echo "BLOCKED"; }

echo "== no policies: everything can talk to everything"
printf 'client   -> web: %s\nintruder -> web: %s\n' "$(probe client)" "$(probe intruder)"

kubectl apply -f netpol-default-deny.yaml >/dev/null; sleep 3
echo; echo "== default-deny-ingress applied"
printf 'client   -> web: %s\nintruder -> web: %s\n' "$(probe client)" "$(probe intruder)"

kubectl apply -f netpol-allow-client.yaml >/dev/null; sleep 3
echo; echo "== allow-client-to-web applied: only role=client should get through"
C="$(probe client)"; I="$(probe intruder)"
printf 'client   -> web: %s\nintruder -> web: %s\n' "$C" "$I"

if [[ "$I" == "ALLOWED" ]]; then
  echo; echo "!! The intruder was NOT blocked: your cluster's network plugin does not enforce NetworkPolicy."
  echo "   (kind's default CNI may not; use Calico/Cilium, or a cluster that enforces them.) The objects were accepted but silently ignored."
else
  echo; echo "Policies are being enforced."
fi
echo; echo "Clean up: kubectl delete networkpolicy default-deny-ingress allow-client-to-web; kubectl delete pod client intruder"
