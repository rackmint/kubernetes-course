#!/usr/bin/env bash
# The everyday kubectl commands, read-only. Needs a cluster.
set -uo pipefail
run() { printf '\n\033[1m$ %s\033[0m\n' "$*"; "$@" 2>&1 | head -${LINES_MAX:-12}; }

run kubectl cluster-info
run kubectl get nodes
run kubectl config get-contexts
run kubectl config current-context
run kubectl get pods -A
run kubectl api-resources
run kubectl explain pod.spec.containers.image
echo; echo "kubectl explain documents every field of every resource from the cluster's own API. Try: kubectl explain deployment.spec.strategy"
