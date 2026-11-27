#!/usr/bin/env bash
# ResourceQuota rejects Pods that exceed or don't declare resources; LimitRange supplies defaults.
set -uo pipefail
cd "$(dirname "$0")"
kubectl apply -f namespace.yaml >/dev/null
kubectl delete limitrange container-defaults -n demo --ignore-not-found >/dev/null
kubectl delete pod --all -n demo >/dev/null 2>&1

echo "== quota in place, NO LimitRange: a Pod with no requests/limits is rejected"
kubectl apply -f resourcequota.yaml
kubectl apply -f pod-no-resources.yaml 2>&1 | head -3

echo; echo "== a Pod that declares its resources is accepted"
kubectl apply -f pod-resources.yaml
kubectl describe resourcequota demo-quota -n demo

echo; echo "== add a LimitRange: now the no-resources Pod gets defaults and is accepted"
kubectl apply -f limitrange.yaml
kubectl apply -f pod-no-resources.yaml
kubectl get pod no-resources -n demo -o jsonpath='{.spec.containers[0].resources}{"\n"}'

echo; echo "== exceed the quota: ask for more pods than allowed"
for i in $(seq 1 11); do kubectl run "filler-$i" --image=busybox:1.36 -n demo --restart=Never -- sleep 3600 2>&1 | grep -i -E 'exceeded|forbidden' | head -1; done
echo; kubectl describe resourcequota demo-quota -n demo | sed -n '/Resource/,$p'
echo; echo "Clean up: kubectl delete namespace demo"
