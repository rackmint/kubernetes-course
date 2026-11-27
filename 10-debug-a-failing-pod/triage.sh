#!/usr/bin/env bash
# The checklist in order: status -> describe events -> logs (current and previous) -> in-container checks.
# Usage: ./triage.sh <pod-name>
set -uo pipefail
POD="${1:?pod name}"
section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

section "1. status"
kubectl get pod "$POD" -o wide

section "2. describe: container state / last state / exit code / reason"
kubectl describe pod "$POD" | grep -E '^\s+(State|Last State|Reason|Exit Code|Restart Count|Ready):|Reason:' | head -12

section "2b. describe: the Events timeline (read the bottom first)"
kubectl describe pod "$POD" | sed -n '/^Events:/,$p'

section "3. logs (current)"
kubectl logs "$POD" --all-containers --tail=20 2>&1 | head -25

section "3b. logs of the LAST CRASHED instance (what you need for a crash loop)"
kubectl logs "$POD" --previous --tail=20 2>&1 | head -25

section "4. namespace-wide events, newest last"
kubectl get events --sort-by=.metadata.creationTimestamp | tail -8

echo
echo "Next, if the Pod is healthy but unreachable: ./request-path-checklist.sh <service>"
echo "Inside the container: kubectl exec -it $POD -- sh   |   no shell? kubectl debug -it $POD --image=busybox:1.36 --target=<container>"
