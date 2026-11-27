#!/usr/bin/env bash
# Create a local single-node cluster. Everything in this repo works on either kind or minikube.
#   ./scripts/create-cluster.sh            # kind (default; needs Docker)
#   ./scripts/create-cluster.sh minikube   # minikube with the Docker driver
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-kind}" in
  kind)
    kind create cluster --name k8s-course --config scripts/kind-config.yaml
    kubectl cluster-info --context kind-k8s-course ;;
  minikube)
    minikube start --driver=docker
    minikube status ;;
  *) echo "Usage: $0 [kind|minikube]" >&2; exit 1 ;;
esac
kubectl get nodes
