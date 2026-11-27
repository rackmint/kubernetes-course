#!/usr/bin/env bash
# A changed ConfigMap doesn't reach running Pods' environment variables: restart on purpose.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f configmap.yaml -f deployment-config.yaml >/dev/null
kubectl rollout status deployment/config-demo --timeout=120s >/dev/null
show() { kubectl exec deploy/config-demo -- sh -c 'echo "LOG_LEVEL in the container: $LOG_LEVEL"'; }

echo "== before"; show
echo; echo "== change the ConfigMap: LOG_LEVEL info -> debug"
kubectl patch configmap web-config --type merge -p '{"data":{"LOG_LEVEL":"debug"}}'
sleep 3; show
echo "(unchanged: environment variables are read once, at container start)"

echo; echo "== restart on purpose"
kubectl rollout restart deployment/config-demo
kubectl rollout status deployment/config-demo --timeout=120s >/dev/null
show
echo
echo "Files from a WHOLE-directory mount refresh eventually, but many apps only read config at startup anyway."
echo "For automation, make the Pod template change whenever the config does (hash annotations, Kustomize configMapGenerator, Helm checksum annotations)."
kubectl apply -f configmap.yaml >/dev/null   # restore LOG_LEVEL=info
