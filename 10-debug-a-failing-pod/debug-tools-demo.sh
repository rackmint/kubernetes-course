#!/usr/bin/env bash
# Getting inside: exec, port-forward, cp, and kubectl debug for images with no shell.
set -uo pipefail
cd "$(dirname "$0")"
kubectl apply -f ../05-deployments/deployment.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
POD="$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')"

echo "== exec: run a command in the container"; kubectl exec "$POD" -- env | grep -E 'HOSTNAME|NGINX_VERSION'
echo; echo "== port-forward: a local port to a port in the Pod (works for svc/NAME too)"
kubectl port-forward "pod/$POD" 8080:80 >/dev/null 2>&1 &
PF=$!; sleep 3
curl -s -o /dev/null -w 'localhost:8080 -> HTTP %{http_code}\n' http://localhost:8080
kill $PF 2>/dev/null
echo; echo "== cp: copy a file out"; kubectl cp "$POD:/etc/nginx/nginx.conf" /tmp/nginx.conf && head -3 /tmp/nginx.conf
echo; echo "== debug: an ephemeral container sharing the Pod's namespaces (for minimal images with no shell or curl)"
echo "kubectl debug -it $POD --image=busybox:1.36 --target=nginx"
echo
echo "Anything you change inside a running container (editing a config file) is lost when the Pod is replaced."
echo "Use exec to INVESTIGATE; make the fix in the image, the manifest, or a ConfigMap."
