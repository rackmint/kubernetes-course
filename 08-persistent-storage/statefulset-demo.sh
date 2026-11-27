#!/usr/bin/env bash
# StatefulSet: stable names, a PVC per replica, and the SAME volume reattached when a Pod is recreated.
set -euo pipefail
cd "$(dirname "$0")"
kubectl apply -f statefulset.yaml
kubectl rollout status statefulset/db --timeout=180s
echo; kubectl get pods -l app=db
echo; echo "== one PVC per replica, created from volumeClaimTemplates"
kubectl get pvc -l app=db 2>/dev/null || kubectl get pvc | grep '^data-db'
echo; echo "== each replica recorded its own identity in its own volume"
for p in db-0 db-1; do printf '%s: ' "$p"; kubectl exec "$p" -- cat /data/id; done

echo; echo "== delete db-0: it comes back as db-0 (same name) and re-attaches the SAME claim and data"
kubectl delete pod db-0
kubectl wait --for=condition=ready pod/db-0 --timeout=180s
printf 'db-0 after recreation: '; kubectl exec db-0 -- cat /data/id
echo
echo "Note: deleting the StatefulSet does NOT delete its PVCs (so data survives): remove them yourself: kubectl delete pvc -l app=db"
echo "Many teams use a managed database or a database operator, keeping only stateless apps in the cluster."
