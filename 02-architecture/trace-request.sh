#!/usr/bin/env bash
# Follow a request from kubectl apply to a running container using the events each component records.
set -euo pipefail
kubectl delete deployment demo --ignore-not-found >/dev/null
echo "== kubectl create deployment demo  (kubectl -> API server -> etcd)"
kubectl create deployment demo --image=nginx:1.25
kubectl rollout status deployment/demo --timeout=120s

echo; echo "== the chain of objects the controllers created: Deployment -> ReplicaSet -> Pod"
kubectl get deployment,replicaset,pods -l app=demo

echo; echo "== events, oldest first: Scheduled (scheduler), Pulling/Pulled/Created/Started (kubelet + runtime)"
kubectl get events --sort-by=.metadata.creationTimestamp | grep -E 'LAST SEEN|demo' | head -20

echo; echo "== who did what? the event source column"
kubectl get events -o custom-columns=REASON:.reason,FROM:.source.component,OBJECT:.involvedObject.kind | grep -E 'REASON|Scheduled|Pulling|Started|ScalingReplicaSet|SuccessfulCreate' | sort -u

kubectl delete deployment demo >/dev/null
echo; echo "Components never call each other directly: each watches the API server for the objects it cares about and reacts."
