#!/usr/bin/env bash
# See the whole-directory mount trap, then the subPath fix.
set -uo pipefail
cd "$(dirname "$0")"
kubectl apply -f configmap.yaml >/dev/null
kubectl delete pod web --ignore-not-found >/dev/null
echo "== mount the ConfigMap over /etc/nginx"
kubectl apply -f pod-mount-over-directory.yaml
sleep 15
kubectl get pod web
kubectl logs web 2>&1 | tail -3
echo; echo "nginx can't find its config: the mount replaced the directory. Fix: subPath (pod-config.yaml) or mount somewhere you own."
kubectl delete pod web --ignore-not-found >/dev/null
