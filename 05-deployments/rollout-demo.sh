#!/usr/bin/env bash
# Rolling update, history, and rollback. Needs a cluster.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f deployment-rollout-tuned.yaml >/dev/null
kubectl rollout status deployment/web --timeout=120s >/dev/null
step() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

step "update the image: only a change to the Pod template triggers a rollout (scaling doesn't)"
kubectl set image deployment/web nginx=nginx:1.26
kubectl rollout status deployment/web --timeout=180s
kubectl get replicaset -l app=web          # a second ReplicaSet: new one scaled up, old one scaled to 0 but kept

step "history"
kubectl rollout history deployment/web

step "roll back to the previous revision"
kubectl rollout undo deployment/web
kubectl rollout status deployment/web --timeout=180s
kubectl get deployment web -o jsonpath='image now: {.spec.template.spec.containers[0].image}{"\n"}'

step "history again: --to-revision picks a specific one"
kubectl rollout history deployment/web
echo
echo "If your manifests live in Git and a tool like Argo CD applies them, prefer 'git revert' over 'rollout undo':"
echo "the undo changes the cluster but not Git, so the two disagree until someone reconciles them."
