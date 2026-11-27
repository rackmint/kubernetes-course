#!/usr/bin/env bash
# Live usage with kubectl top (needs the metrics server: ../scripts/install-metrics-server.sh).
set -uo pipefail
kubectl top nodes || { echo "Metrics API not available: run ./scripts/install-metrics-server.sh (kind) or minikube addons enable metrics-server"; exit 1; }
kubectl top pods -A
