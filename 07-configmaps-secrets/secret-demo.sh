#!/usr/bin/env bash
# Secrets: create, consume, and see what base64 does and doesn't protect.
set -euo pipefail
cd "$(dirname "$0")"
kubectl delete pod web --ignore-not-found >/dev/null
kubectl apply -f secret.yaml
kubectl apply -f pod-secret.yaml
kubectl wait --for=condition=ready pod/web --timeout=120s

echo; echo "== base64 is an ENCODING, not encryption: anyone who can read the Secret can decode it"
kubectl get secret db-credentials -o jsonpath='{.data.password}'; echo
kubectl get secret db-credentials -o jsonpath='{.data.password}' | base64 -d; echo

echo; echo "== the trailing-newline trap when encoding by hand"
printf 'with -n:    '; echo -n 'S3cr3t-value' | base64
printf 'without -n: '; echo    'S3cr3t-value' | base64
echo "The second one's decoded value ends in a newline: authentication fails in confusing ways."

echo; echo "== the same Secret as an env var (easy to leak) and as a file"
kubectl exec web -- env | grep DB_PASSWORD
kubectl exec web -- ls /etc/creds
kubectl exec web -- cat /etc/creds/password; echo

echo; echo "By default Secrets are also stored UNENCRYPTED in etcd. Protect them with RBAC (anyone who can create a Pod in a namespace can mount its Secrets),"
echo "encryption at rest (or your cloud's key management), and an external secret manager if your requirements are strict."
