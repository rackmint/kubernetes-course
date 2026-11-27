#!/usr/bin/env bash
# Look at the components of YOUR cluster. Needs a cluster.
set -uo pipefail
section() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

section "nodes (control-plane role: on a local cluster one node plays both roles)"
kubectl get nodes -o wide

section "control plane components run as Pods in kube-system (kubeadm/kind/minikube); managed clouds hide them"
kubectl get pods -n kube-system -o wide

section "the API server is the front door: ask it for its health and what it serves"
kubectl get --raw='/readyz?verbose' | head -12
echo "..."; echo "resource types the API server knows: $(kubectl api-resources --no-headers | wc -l)"

section "node components: kubelet reports status, runtime shown per node"
kubectl get nodes -o custom-columns=NAME:.metadata.name,KUBELET:.status.nodeInfo.kubeletVersion,RUNTIME:.status.nodeInfo.containerRuntimeVersion,OS:.status.nodeInfo.osImage

section "kube-proxy and the network plugin (CNI) run on every node"
kubectl get pods -n kube-system | grep -iE 'proxy|kindnet|calico|cilium|flannel|weave' || echo "(none matched by name)"
