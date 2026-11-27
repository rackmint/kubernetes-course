#!/usr/bin/env bash
# Create a deliberately failing workload, wait, and show the symptom plus a hint for where to look.
#   ./break.sh pending | image-pull | crashloop | missing-config | not-ready | service-selector-mismatch | oom
set -uo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  pending)        F=pending.yaml;        WAIT=8;  HINT="kubectl describe pod pending-demo   -> Events: Insufficient cpu" ;;
  image-pull)     F=image-pull.yaml;     WAIT=20; HINT="kubectl describe pod image-typo     -> Events: Failed to pull image \"ngnix:1.25\"" ;;
  crashloop)      F=crashloop.yaml;      WAIT=20; HINT="kubectl logs deployment/crashy --previous   -> fatal: DB_URL is not set" ;;
  missing-config) F=missing-config.yaml; WAIT=8;  HINT="kubectl describe pod missing-config -> configmap \"this-configmap-does-not-exist\" not found" ;;
  not-ready)      F=not-ready.yaml;      WAIT=15; HINT="kubectl describe pod not-ready      -> Readiness probe failed: HTTP probe failed with statuscode: 404" ;;
  service-selector-mismatch) F=service-selector-mismatch.yaml; WAIT=15; HINT="./request-path-checklist.sh wrong-selector   -> selector app=webapp matches no Pods; EndpointSlice empty" ;;
  oom)            kubectl apply -f ../09-resources-probes/pod-oomkilled.yaml; sleep 20; kubectl get pod oomer
                  echo; echo "Look at: kubectl describe pod oomer  -> Last State: Terminated, Reason: OOMKilled (exit 137)"; exit 0 ;;
  *) echo "Usage: $0 pending|image-pull|crashloop|missing-config|not-ready|service-selector-mismatch|oom" >&2; exit 1 ;;
esac

kubectl apply -f "$F"
echo "waiting ${WAIT}s for the symptom..."; sleep "$WAIT"
echo; kubectl get pods -o wide
echo; echo "Where to look: $HINT"
echo "Systematic triage: ./triage.sh <pod-name>"
